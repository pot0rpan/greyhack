// Price   ¦  100btc
// Mission ¦ Crack this string and found the real word : 
// 45880805242880-1072693248-107085824026705924243456422707216384081640265400042152755218874928

// Source Code :

Operation=function(Op,Pass)
    out = []
    i = 0
    for p in Pass
        if i >= Pass.len-1 then 
            out.push(bitwise(Op,p,Pass[0]))
        else
            out.push(bitwise(Op,p,Pass[i+1]))
        end if
        i = i + 1
    end for
    return out
end function

IsEven=function(num)
    if num % 2 == 0 then return true
    return false
end function

MessIt=function(Password)
    Pass = []
    for c in Password
        Pass.push(code(c))
    end for
    // Op = Operation("<<",Pass)
    // Op = Operation("^",Op)
    // Op = Operation("&",Op)
    // Op = Operation("|",Op)
    Op = Operation("|",Pass)
    Op = Operation("&",Op)
    Op = Operation("^",Op)
    Op = Operation("<<",Op)
    Raw_1 = []
    Raw_2 = []
    i = 0
    for p in Op
        if IsEven(i) then
            Raw_1.push(p)
        else
            Raw_2.push(p)
        end if
    i = i + 1
    end for
    if Raw_2.len < Raw_1.len then Raw_2.push(1111111)
    
    BitWiZe = []
    for r in range(0,Raw_1.len-1)
        BitWiZe.push(bitwise("^",Raw_1[r],Raw_2[r]))
    end for
    return BitWiZe.join("")
end function


Password = params[0]
print(MessIt(Password))

// 100btc is give to the first who crack the real word
// Mp Me with the proof and the source code of the cracker.