SellerPTC = "Poot" //The PTC account that will recive the money, can be your account or someone elses
Price = "1" //The price you want to sell for
Info = "placeholder" //If you want to sell a file this is where you put the path to that file, it can also be used with current_date, "placeholder" is just a placeholder
ShopOwnerPTC = "Poot" //Your PTC account username
SecretShopKey = "cfe9b0340646d4f743ac99cf1472e50a" //Your PTC SecretShopKey can be seen by using "PTC login" in the PTC client

if params.len == 6 then
	//Checks if the transaction was completed
	//[taker]+[money]+[info]+[random]+[owner]+[key]
	if params[5] != md5(params[0]+params[1]+params[2]+params[3]+params[4]+SecretShopKey) then exit("Shop Security Values Do Not Match")    
else
	Random = str(rnd()) //Creates a random string for added security, you can use other methods to create this string but it needs to be at least 15 characters long
	if not get_shell.host_computer.File(home_dir+"/PTC") then exit(home_dir+"/PTC missing. Download the PTC client") //Checks if the PTC client can be found on the computer
	//PTC: [action] [payee] [pass] [seller] [price] [info:random:shop:md5(key+seller+price+info+random+shop)]
	//Launches the PTC with the information needed for a transaction
	exit(get_shell.launch(home_dir+"/PTC", "transfer user_input_name user_input_pass "+SellerPTC+" "+Price+" "+Info+":"+Random+":"+ShopOwnerPTC+":"+md5(SecretShopKey+SellerPTC+Price+Info+Random+ShopOwnerPTC)))
end if

//Players running this script need to pay 1 PTC everytime they run it to continue past this point
print("Running paid for script")
