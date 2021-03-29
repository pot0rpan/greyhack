ACCOUNTS = [] // { title, user, pass }
ACCOUNTS.push({ "title": "BTC", "user": "Pot", "pass": "password" })
MASTER_PASS = "password"

selfSrc = ""

rebuildSelf = function()
  // top = "ACCOUNTS = ["
  _accounts = []
  for acc in ACCOUNTS
    _accounts.push("{ ""title"": """ + acc.title + """, ""user"": """ + acc.user + """, ""pas"": """ + acc.pass + """}")
  end for
  
end function



pass = user_input("Master password >")

if pass == MASTER_PASS then
  while true
    print("[1] Show passwords [2] Add password")
    choice = user_input("choice>").to_int
    if choice == 1 then
      lines = ["SERVICE USER PASS"]
      for acc in ACCOUNTS
        lines.push(acc.title + " " + acc.user + " " + acc.pass)
      end for
      print(format_columns(lines.join("\n")))
    else if choice == 2 then
      acc = {}
      acc.title = user_input("Account title")
      acc.user = user_input("Account user")
      acc.pass = user_input("Account pass")
      ACCOUNTS.push(acc)
      // TODO: Rebuild self with updated ACCOUNTS[]
    end if
  end while
end if