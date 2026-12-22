# User and Group Creation and Management

## What I Created

- Created a shared project folder inside `/srv`
- Created users: `dev1`, `ops1`, `intern1`
- Created groups: `projects`

## What I Configured

- Changed the group of the `/srv/projects` folder to the `projects` group
- Used `setgid` to configure group permissions with the id `775`
- Configured ACL for the `/srv/projects` folder so that every directory or file created inside it will inherit it's permissions
- Add `dev1` and `ops1` into the `projects` group to give them access to the project folder
- `intern1` was not added to the group and belongs to others to enforce read and execute permissions only
- Add `ops1` to the sudo group to give sudo permissions

## Commands Used

| Command | Definition |
| **chmod** | Used to configure permissions (e.g directory, user, group)
| **chown** | Used to configure ownership |
| **mkdir** | Used to create directories |
| **useradd** | Used to create or add users |
| **usermod** | Used to modify users |
| **userdel** | Used to delete users |
| **groupadd** | Used to create or add groups |
| **groupmod** | Used to modify groups |
| **groupdel** | Used to delete groups |

## Lab Testings

- Projects directory group
  [Project directory group](../lab-screenshots/week-3/projects-dir-group.png)
- Project directory ACL
  [Project directory ACL](../lab-screenshots/week-3/projects-dir-acl.png)
- User Groups
  [User details](../lab-screenshots/week-3/user-details.png)
- dev1 read and write test
  [dev1 rw test](../lab-screenshots/week-3/dev1-rw-test.png)
- ops1 rw test
  [ops1 rw](../lab-screenshots/week-3/ops1-rw-test.png)
  [ops1 write](../lab-screenshots/week-3/ops1-write-test.png)
- ops1 sudo test
  [ops1 sudo](../lab-screenshots/week-3/ops1-sudo-test.png)
- intern1 read and write test
  [intern1 rw](../lab-screenshots/week-3/intern1-rw-test.png)

## Other notes

- `/etc/passwd` contains the user list of the system
- `/etc/groups` contains the group list of the system
- `stickybit` config that prevents user to modify files, directories and other things that are not theirs
