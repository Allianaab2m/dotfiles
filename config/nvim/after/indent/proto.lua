-- 標準の indent/proto.vim は cindent（C 用）を使うため、protovalidate のオプションのような
-- `[ ... ]` や `{ ... }` のメッセージリテラルを崩す（`in:` をラベル扱いして 0 桁目に戻す等）。
-- 入力中は括弧の開閉だけで素直に決め、最終的な整形は保存時の buf format に任せる
vim.bo.cindent = false
vim.bo.smartindent = false
vim.bo.indentexpr = "v:lua.ProtoIndent()"
vim.bo.indentkeys = "0},0],0),!^F,o,O"

function _G.ProtoIndent()
  local lnum = vim.v.lnum
  local prev = vim.fn.prevnonblank(lnum - 1)
  if prev == 0 then
    return 0
  end

  local indent = vim.fn.indent(prev)
  local prev_line = vim.fn.getline(prev):gsub("%s*//.*$", "")
  if prev_line:match("[%[{(]%s*$") then
    indent = indent + vim.fn.shiftwidth()
  end
  if vim.fn.getline(lnum):match("^%s*[%]})]") then
    indent = indent - vim.fn.shiftwidth()
  end

  return math.max(indent, 0)
end

vim.b.undo_indent = (vim.b.undo_indent or "") .. "|setlocal indentexpr< indentkeys< cindent< smartindent<"
