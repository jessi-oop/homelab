# Linux Cheatsheet Practiced and Learned in Overthewire Bandit

---

## Redirection Commands
| Command | Description |
| --- | --- |
|**>**| Replace the whole content of the file |
|**>>**| Appends new content to the end of the file |
|**2>**| Redirects standard error to a file |
|**2>/dev/null**| Redirects errors to the black hole or the null device which immediately discards everything written in it to reduce noise in the terminal when performing an action|
|**2>&1**| Redirects standard output and error to the same file (e.g. `cmd > file 2>&1`) |

## System navigation and supervision commands
| Command | Description |
| --- | --- |
|**less**| Presents the contents of a file in an interactive viewer so you can read and interact with it more cleanly specially for big text files|
|**man**| Opens the manual page for terminal commands |
|**systemctl**| The command you use to interact with systemd|
|**journalctl**| The tool or command to use when and for reading logs|
|**blame**| See what unit takes longest to start|
|**critical-chain**| See the chain of units that boot actually waited on|

## Level 0
* Goal: SSH into the host
* Commands Used:
    * ssh -p port_number username@username_host
* Password found: [redacted]

## Level 1
* Goal: Password is inside a file with a dashed filename
* Approach:
    * Used the ./ prefix so that the terminal won't think of the dash in the filename as a command flag
* Commands used:
    * ssh, ls, cat
* Password found: [redacted]

## Level 2
* Goal: The password is inside the file with a dashed and has spaces in its filename
* Approach:
    * Enclosed the filename with quotation marks and then prefixed it with ./ to print the content so the terminal will treat the things inside as a single item
* Commands used:
    * ssh, ls, cat
* Password found: [redacted]

## Level 3
* Goal: Password is inside a hidden file in the inhere directory
* Approach:
    * Used ls -la to print all contents including hidden files and directory
* Commands used:
    * ssh, ls, ls -la, cat
* Password found: [redacted]

## Level 4
* Goal: Password is stored in the only file that is human readable
* Approach:
    * Used the command file ./* to determine the file type of each filename
* Commands used:
    * ssh, ls, cat, file
* Password found: [redacted]

## Level 5
* Goal: Password is located inside a file that is inside one of the directories in the inhere directory
    * File properties: Human readable, 1033 bytes in size, and not executable
* Approach:
    * Used the find command to comb through the directories using flags -type f, -size, and ! -executable
* Commands used:
    * ssh, ls, cat, find
* Flags used:
    * -type, -size, -executable
* Password found: [redacted]

## Level 6
* Goal: Password is inside a file somewhere in the server owned by user bandit7, group bandit6, and 33 bytes in size
* Approach:
    * Searched through files using `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null`. 2>/dev/null redirects all errors and  unnecessary noise in performing the search. 
* Commands used:
    * ssh, ls, cat, find, grep
* Flags used:
    * -type, -user, -group, -size
* Password found: [redacted]

## Level 7
* Goal: Password is inside the file data.txt next to the word millionth
* Approach:
    * Used cat to print the content and piped it to grep to search for the word millionth
* Commands used:
    * ssh, ls, cat, grep
* Password found: [redacted]

## Level 8
* Goal: Password is in the data.txt file and is the only line that occurs once
* Approach:
    * Used cat to print the file content, piped to sort, then piped to uniq with the -u flag to isolate unique lines
* Commands used:
    * ssh, ls, cat, sort, uniq
* Flags used:
    * -u
* Password found: [redacted]

## Level 9
* Goal: Password is inside data.txt and is the only human readable string preceded by '='
* Approach:
    * Piped file content to strings to find printable sequences, then piped to grep targeting '='
* Commands used:
    * ssh, ls, cat, strings, grep
* Password found: [redacted]

## Level 10
* Goal: Password is inside data.txt encoded using base64
* Approach: 
    * Decoded the file using base64 -d and piped to cat to display the result
* Commands used:
    * base64, cat, ls
* Flags used:
    * -d
* Password found: [redacted]

## Level 11
* Goal: Password is inside data.txt encrypted using ROT13
* Approach:
    * Used the tr command along with character sets 'A-Za-z' and 'N-ZA-Mn-za-m' to translate contents
* Commands used:
    * ls, tr, cat
* Password found: [redacted]

## Level 12
* Goal: Password is inside data.txt which is a hexdump repeatedly compressed
* Approach:
    * Made a temporary directory using mktemp -d to work in and copied the file there
    * Used xxd -r to revert the hexdump into binary format
    * Used file to identify compression or file type
    * Repeatedly used gzip -dc and bzip2 -dc for compression layers
    * Used tar -xO to extract archived layers
    * Decompressed until reaching the final plain text file
* Commands used:
    * ls, mktemp, cp, mv, file, xxd, gzip, bzip2, tar, cat
* Flags used:
    * mktemp: -d
    * xxd: -r
    * gzip: -dc
    * bzip2: -dc
    * tar: -xO
* Password found: [redacted]

## Level 13
* Goal: An SSH private key is provided instead of a password to connect to the next level
* Approach:
    * Used scp to copy the SSH private key file to local machine, then used ssh -i private_key_file to log into the next level
* Password: [redacted]

## Level 14
* Goal: To get the password for level 15, send the password of the current level to localhost port 30000
* Approach:
    * Cat the password and pipe and used nc for transferring the password to the localhost
* Commands used:
    * ls, cat, nc and |
    * cat /etc/bandit_pass/bandit14 | nc localhost 30000
* Password: [redacted]

## Level 15
* Goal: Send the password for the current level to localhost port 30001 using SSL/TLS
* Approach:
    * Used openssl s_client to connect and send the password to the target machine
* Commands used:
    * openssl, s_client, cat, echo
* Flags used:
    * -connect, -quiet
* Password: [redacted]

## Level 16:
* Goal: Submit the password of the current level to a port that has a SSL/TLS service running. The port is one in the range of port 31000-32000
* Approach:
    * Used nmap -p -sV to scan the port range and filter it so that the returned outputs are those that have SSL as a service. Then sent the password using openssl s_client -connect
* Commands used:
    * nmap, openssl, s_client, echo
* Flags used:
    * -p, -sV, -quiet, -ign_eof

## Level 17:
* Goal: The password for the next level is in the file passwords.new and it is the only line/entry that has been changed from passwords.old.
* Approach:
    * Used diff to compare if the 2 files have differences, then pipe it to grep and use -v -f flags to get the line that doesn’t have a match between the 2 files.
* Commands used:
    * ls, cat, diff, grep
* Flags used:
    * -v, -f
* Password: [redacted]

## Level 18:
* Goal: The password is inside the readme file in the home directory, but when you login via ssh you immediately get logged out cause someone modified the .bashrc file.
* Approach:
    * Used a temporary shell using the -t flag and “bash --norc” to bypass the automatic execution of the .bashrc file when logging in via normal ssh.
* Commands used:
    * ssh, ls, cat, bash
* Flags used:
    * -t, --norc
* Password: [redacted]

## Level 19:
* Goal: The password is still inside /etc/bandit_pass/bandit19 but you can only open it if you have the privilege of bandit 20 since bandit20 owns it.
* Approach:
    * Ran the setuid binary file in the home directory to temporarily escalate my current user privilege and get bandit20 permissions and then used cat to print the password.
* Commands used:
    * whoami, cat
* Password: [redacted]

## Level 20:
* Goal: The password for the next level can be obtained by running the setuid binary to establish a connection to localhost through the specified port. Once a connection is established, it reads a line from the connection, compares the input from the previous level password and then sends back the password for the next level if it matches.
* Approach:
    * Used tmux to create another terminal session and then split the screen. Used nc to listen to a connection from one pane and specified the port to be used (port 12345). Once connection was established, pasted the password from the previous level in the listening pane and then got the next level password in the connection establishing pane.
* Commands used:
    * ls, tmux, nc
* Flags used:
    * -l, -p
* Password: [redacted]


# Extra commands:
* shellcheck
    * used to check for common mistakes in scripts


