-- gotestsum は mise でプロジェクトごとに入れるので、shim はあっても動かないことがある。
-- 実際に起動できたときだけ使い、だめなら go test -json に戻す
return function()
	local ok, res = pcall(function()
		return vim.system({ "gotestsum", "--version" }):wait()
	end)
	return (ok and res.code == 0) and "gotestsum" or "go"
end
