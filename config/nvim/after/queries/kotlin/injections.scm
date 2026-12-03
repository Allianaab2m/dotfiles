;; extends

; SQL strings tagged with an IntelliJ style marker comment:
;
;   // language=SQL
;   val sql = """
;       SELECT * FROM users
;   """.trimIndent()
;
; #has-language-comment? is defined in lua/config/treesitter.lua.
((string_literal
  (string_content) @injection.content)
  (#has-language-comment? @injection.content "sql")
  (#set! injection.language "sql"))
