Timer = {}

Timer.start = function()
	hrMin = current_date.split(" ")[-1].split(":")
	min = hrMin[1].to_int + (hrMin[0].to_int * 60)
	
	Timer.startTime = min
end function

Timer.stop = function()
	hrMin = current_date.split(" ")[-1].split(":")
	gameMin = hrMin[1].to_int + (hrMin[0].to_int * 60)
	
	elapsedGMin = gameMin - Timer.startTime
	if elapsedGMin < 0 then elapsedGMin = elapsedGMin + 1440
	elapsedRSec = elapsedGMin * 4
	
	Timer.elapsedSec = elapsedRSec
	return elapsedRSec
end function


// --- USAGE / TEST ---
// Timer.start()

// while true
// 	hrMin = current_date.split(" ")[-1].split(":")
// 	min = hrMin[1].to_int + (hrMin[0].to_int * 60)
	
// 	if min >= Timer.startTime + 1 then break
// end while

// exit(Timer.stop() + " seconds elapsed")
