#!/usr/bin/perl
# ai-budget ウィジェットの provider。OmniWM とは stdin / stdout の JSON Lines でやりとりする
# （https://omniwm.app/omnishell/reference/providers/）。
# refreshMinutes ごと，または "refresh" アクションを受けたときに ccusage で今月の利用額を集計し，
#   ["state", "cost", 137.4]  ["state", "updated", "14:05"]  ["state", "error", null]
# を送る。stdin が閉じたら（OmniWM がウィジェットを止めたら）終わる。
# 追加のモジュールを入れなくて済むよう，macOS 標準の perl と JSON::PP だけで書いている。
use strict;
use warnings;
use JSON::PP;
use IO::Select;
use POSIX qw(strftime);

$| = 1;
my $json = JSON::PP->new->canonical->allow_nonref;

my $options = eval { decode_json($ENV{OMNIWM_PROVIDER_OPTIONS} // '{}') } || {};
my $interval = 60 * (($options->{refreshMinutes} // 15) || 15);

# OmniWM から起動されると PATH に Nix のプロファイルが入っていないので，置き場所を直接探す
my $user = getpwuid($<);
my ($ccusage) = grep { -x $_ } (
    "/etc/profiles/per-user/$user/bin/ccusage",
    "$ENV{HOME}/.nix-profile/bin/ccusage",
    map { "$_/ccusage" } split(/:/, $ENV{PATH} // ''),
);

sub send_frame {
    print $json->encode([@_]), "\n";
}

# 今月の合計（USD）を返す。失敗したら undef とエラー文を返す
sub monthly_cost {
    return (undef, 'ccusage not found') unless $ccusage;
    my $since = strftime('%Y%m01', localtime);
    my $period = strftime('%Y-%m', localtime);
    open(my $fh, '-|', $ccusage, 'monthly', '--json', '--since', $since)
        or return (undef, "cannot run ccusage: $!");
    my $output = do { local $/; <$fh> };
    close($fh);
    return (undef, "ccusage exited with status " . ($? >> 8)) if $?;
    my $report = eval { decode_json($output) } or return (undef, 'ccusage output is not JSON');
    my $total = 0;
    for my $month (@{ $report->{monthly} || [] }) {
        $total += $month->{totalCost} // 0 if ($month->{period} // '') eq $period;
    }
    return ($total, undef);
}

sub refresh {
    my ($cost, $error) = monthly_cost();
    if (defined $cost) {
        send_frame('state', 'cost', $cost + 0);
        send_frame('state', 'updated', strftime('%H:%M', localtime));
    }
    # 失敗しても前回の金額は残し，エラーだけ知らせる
    send_frame('state', 'error', $error);
    return ($cost, $error);
}

sub handle {
    my ($line) = @_;
    my $frame = eval { decode_json($line) };
    return unless ref $frame eq 'ARRAY' && ($frame->[0] // '') eq 'action';
    my (undef, $id, $name) = @$frame;
    if ($name eq 'refresh') {
        my ($cost, $error) = refresh();
        send_frame('result', $id, defined $cost ? JSON::PP::true : JSON::PP::false, defined $cost ? $cost + 0 : $error);
    } else {
        send_frame('result', $id, JSON::PP::false, "unknown action: $name");
    }
}

my $stdin = IO::Select->new(\*STDIN);
my $buffer = '';
my $next = 0;
while (1) {
    my $wait = $next - time;
    if ($wait <= 0) {
        refresh();
        $next = time + $interval;
        next;
    }
    next unless $stdin->can_read($wait);
    my $read = sysread(STDIN, my $chunk, 65536);
    last unless $read;
    $buffer .= $chunk;
    while ($buffer =~ s/\A([^\n]*)\n//) {
        handle($1);
    }
}
