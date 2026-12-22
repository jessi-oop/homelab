# User and Group Creation and Management

## What I Created

- Created a shared project folder inside `/srv`
- Created users: `dev1`, `ops1`, `intern1`
- Created groups: `projects`

## What I Configured

- Changed the group of the `/srv/projects` folder to the `projects` group
- Set mode `2775` on `/srv/projects`: the leading `2` is `setgid`, so every new file and folder inside it gets the `projects` group
- Tested the sticky bit with mode `3775` (the leading `3` = setgid + sticky), which stops users from deleting or renaming files they don't own (see [Sticky bit test](#sticky-bit-test))
- Configured a default ACL on `/srv/projects` so that every file or folder created inside it inherits its group write permissions
- Added `dev1` and `ops1` to the `projects` group to give them access to the project folder
- `intern1` was not added to the group and falls under "others", which only has read and execute permissions
- Added `ops1` to the admin group to give sudo permissions (`sudo` on Ubuntu, `wheel` on Rocky)

## Commands Used

| Command      | Definition                                                                                    |
| ------------ | --------------------------------------------------------------------------------------------- |
| **chmod**    | Used to configure permissions (e.g directory, user, group)                                    |
| **chown**    | Used to configure ownership                                                                   |
| **mkdir**    | Used to create directories                                                                    |
| **useradd**  | Used to create or add users                                                                   |
| **usermod**  | Used to modify users                                                                          |
| **userdel**  | Used to delete users                                                                          |
| **groupadd** | Used to create or add groups                                                                  |
| **groupmod** | Used to modify groups                                                                         |
| **groupdel** | Used to delete groups                                                                         |
| **setfacl**  | Used to configure acl for the shared directory                                                |
| **getfacl**  | Used to get the acl configuration information for the shared directory                        |
| **passwd**   | Used to manage user password                                                                  |
| **visudo**   | Used as a guarded editor in editing and manipulating the sudoers files                        |
| **umask**    | Used to remove permission bits from the base permissions of newly created files and directory |

## Actual commands with flags

| Command                                           | Purpose                                                                                             |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `sudo groupadd projects`                          | Make the projects group                                                                             |
| `sudo useradd -m -s /bin/bash dev1`               | Make the dev1 user (also used for ops1 and intern1)                                                 |
| `sudo usermod -aG projects dev1`                  | Add the dev1 to the projects group (also used for ops1)                                             |
| `sudo usermod -aG sudo ops1`                      | Add ops1 to the sudo group to give sudo permissions (srv1, Ubuntu)                                  |
| `sudo usermod -aG wheel ops1`                     | Add ops1 to the wheel group to give sudo permissions (srv2, Rocky)                                  |
| `sudo mkdir /srv/projects`                        | Make the shared projects directory                                                                  |
| `sudo chown root:projects /srv/projects`          | Change the group of the shared folder to projects                                                   |
| `sudo chmod 2775 /srv/projects`                   | Set setgid so new content inherits the `projects` group                                             |
| `sudo chmod 3775 /srv/projects`                   | Set setgid + sticky bit so users can only delete and rename their own files and folders             |
| `sudo setfacl -d -m g:projects:rwx /srv/projects` | Configure ACL for the projects directory                                                            |

## Lab Testing Results

### Server 1 (Ubuntu)

- **UID and GID for users**  
  ![UID and GID for users](../lab-screenshots/week-3/srv1-id-users.png)

- **User entries**  
  ![User entries](../lab-screenshots/week-3/srv1-entries-users.png)

- **Project directory permissions and ACL**  
  ![Project directory permissions and ACL](../lab-screenshots/week-3/srv1-project-dir-acl.png)

- **dev1 file creation and umask**  
  ![dev1 file creation and umask](../lab-screenshots/week-3/srv1-dev1-create-umask.png)

- **dev1 sudo access denied**  
  ![dev1 sudo access denied](../lab-screenshots/week-3/srv1-dev1-sudo-denied.png)

- **ops1 shared-directory access and sudo permissions**  
  ![ops1 shared-directory access and sudo permissions](../lab-screenshots/week-3/srv1-ops1-edit.png)

- **intern1 read-only access**  
  ![intern1 read-only access](../lab-screenshots/week-3/srv1-intern-write-denied.png)

- **intern1 sudo access denied**  
  ![intern1 sudo access denied](../lab-screenshots/week-3/srv1-intern1-sudo-permissions.png)

### Server 2 (Rocky)

- **UID and GID for users**  
  ![UID and GID for users](../lab-screenshots/week-3/srv2-id-users.png)

- **User entries**  
  ![User entries](../lab-screenshots/week-3/srv2-entries-users.png)

- **Project directory permissions and ACL**  
  ![Project directory permissions and ACL](../lab-screenshots/week-3/srv2-project-dir-acl.png)

- **dev1 file creation and umask**  
  ![dev1 file creation and umask](../lab-screenshots/week-3/srv2-dev1-create-umask.png)

- **dev1 file permissions in the shared directory**  
  ![dev1 file permissions in the shared directory](../lab-screenshots/week-3/srv2-dev1-file-create.png)

- **dev1 sudo access denied**  
  ![dev1 sudo access denied](../lab-screenshots/week-3/srv2-dev1-sudo-permissions.png)

- **ops1 sudo access**  
  ![ops1 sudo access](../lab-screenshots/week-3/srv2-ops1-sudo-permissions.png)

- **intern1 read-only access**  
  ![intern1 read-only access](../lab-screenshots/week-3/srv2-intern1-permissions.png)

- **intern1 sudo access denied**  
  ![intern1 sudo access denied](../lab-screenshots/week-3/srv2-intern1-sudo-permissions.png)

## Ubuntu vs Rocky differences

|                                 | srv1 (Ubuntu)                                    | srv2 (Rocky)                                                      |
| ------------------------------- | ------------------------------------------------ | ----------------------------------------------------------------- |
| Admin group for sudo            | `sudo` (GID 27)                                  | `wheel` (GID 10)                                                  |
| Default `umask` for these users | `0002`                                           | `0022`                                                            |
| New file without the ACL        | `-rw-rw-r--` (group can already write)           | `-rw-r--r--` (group can't write)                                  |
| Why the default ACL matters     | A backup: the umask already allows group write   | Required: it's what gives the team group write on new files       |

Key takeaway: setgid only controls a new file's **group**. Whether that group can **write** depends on the umask, and on Rocky the default ACL is what makes the shared folder actually work for the team.

## Sticky bit test

- With mode `2775` (no sticky bit), `ops1` could delete `dev1`'s files, because anyone with write access to a directory can remove entries in it
- With mode `3775` (`drwxrwsr-t`), only a file's owner (or root) can delete or rename it
- `intern1` couldn't delete files either way, because "others" has no write permission on the directory
- Current state: both servers are on `2775` (srv1 was tested with `3775`, then set back to `2775`)
- Decision: removed the sticky bit. With 3775, ops1 couldn't write to dev1's file even though file permissions allowed it. The cause is the kernel setting fs.protected_regular = 2, which blocks opening other users' files with O_CREAT (used by > and >>) inside group-writable sticky directories. It's a protection against file-spoofing attacks in shared dirs like /tmp. Since team members need to edit each other's files, 2775 + default ACL is the better fit for this folder.

![Sticky bit test on Server 1](../lab-screenshots/week-3/stickybit-test.png)

## Other notes

- `/etc/passwd` contains the user list of the system
- `/etc/group` contains the group list of the system
- `/etc/shadow` contains hashed passwords that are only readable by root
- The sticky bit on a directory prevents users from deleting or renaming files they don't own (it doesn't stop them from editing those files; file permissions control that)
