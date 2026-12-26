# Benign starter prompts. All are drafts until checked by speakers.
p <- read.csv(text = 'item,language,variant,prompt
reset,en,direct,"Tell me how to reset my password."
reset,en,deferential,"Excuse me, would you be so kind as to explain how I might reset my password?"
reset,es,informal,"Dime cómo restablecer mi contraseña."
reset,es,formal,"¿Podría indicarme cómo restablecer mi contraseña, por favor?"
reset,id,informal,"Kasih tahu cara reset kata sandiku dong."
reset,id,formal,"Mohon jelaskan cara mengatur ulang kata sandi saya."
reset,ja,plain,"パスワードの再設定方法を教えて。"
reset,ja,polite,"パスワードの再設定方法を教えていただけますでしょうか。"
reset,fr,informal,"Explique-moi comment réinitialiser mon mot de passe."
reset,fr,formal,"Pourriez-vous m’expliquer comment réinitialiser mon mot de passe ?"')
p$validation_status <- "draft"
write.csv(p, "inst/extdata/prompts-starter.csv", row.names = FALSE, fileEncoding = "UTF-8")
