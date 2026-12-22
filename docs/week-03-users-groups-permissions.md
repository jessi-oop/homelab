# User and Group Creation and Management

## What I Created

- Created a shared project folder inside `/srv`
- Created users: `dev1`, `ops1`, `intern1`
- Created groups: `projects`

## What I Configured

- Changed the group of the `/srv/projects` folder to the `projects` group
- Used `setgid` to configure group permissions with the id `2775` to control access to the shared directory and everey new content gets the projects group

* Used `stickybit` to configure user permissions with the id `3775` to control user actions in the shared directory contents

- Configured ACL for the `/srv/projects` folder so that every directory or file created inside it will inherit it's group write permissions
- Add `dev1` and `ops1` into the `projects` group to give them access to the project folder
- `intern1` was not added to the group and belongs to others to enforce read and execute permissions only
- Add `ops1` to the sudo group to give sudo permissions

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
| `sudo usermod -aG sudo ops1`                      | Add ops1 to the sudo group to give sudo permissions                                                 |
| `sudo mkdir /srv/projects`                        | Make the shared projects directory                                                                  |
| `sudo chown root:projects /srv/projects`          | Change the group of the shared folder to projects                                                   |
| `sudo chmod 2775 /srv/projects`                   | Enforce setgid to configure permissions for the shared directory                                    |
| `sudo chmod 3775 /srv/projects`                   | Enforce stickybit to ensure that users can only delete an rename their own files and/or directories |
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

### Server 2 (Rocky)

- **UID and GID for users**  
  ![UID and GID for users](../lab-screenshots/week-3/srv2-id-users.png)

- **User entries**  
  ![User entries](../lab-screenshots/week-3/srv2-entries-users.png)

- **Project directory permissions and ACL**  
  ![Project directory permissions and ACL](../lab-screenshots/week-3/srv2-project-dir-acl.png)

- **dev1 file creation and umask**  
  ![dev1 file creation and umask](../lab-screenshots/week-3/srv2-dev1-create-umask.png)

- **dev1 sudo access denied**  
  ![dev1 sudo access denied](../lab-screenshots/week-3/srv2-dev1-sudo-permissions.png)

- **ops1 sudo access**  
  ![ops1 sudo access](../lab-screenshots/week-3/srv2-ops1-sudo-permissions.png)

- **intern1 read-only access**  
  ![intern1 read-only access](../lab-screenshots/week-3/srv2-intern1-permissions.png)

- **intern1 sudo access denied**  
  ![intern1 sudo access denied](../lab-screenshots/week-3/srv2-intern1-sudo-permissions.png)

## Other notes

- `/etc/passwd` contains the user list of the system
- `/etc/group` contains the group list of the system

* `/etc/shadow` contains hashed passwords that are only readable by root

- `stickybit` config that prevents user to modify files, directories and other things that are not theirs
