# Set Up Command Server

1. Add a password for the bot user, then place a built `handler` binary at `/root/handler`

2. Add IP and bot pass to infector.src and place it at `/root/infector.src`

3. Run `handler` with no args to initialize everything

From now on, bots will connect and execute `handler` with args to instruct it

## Controller Script

`controller` can be ran (after handler init) to command bots to execute code
