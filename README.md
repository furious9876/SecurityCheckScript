# SecurityCheckScript
Automates the process of checking certain security concerns of a Unix System

This was developed for the CyberPatriots competition. If you are not on MY team then do NOT use (or attempt to contribute to) this script; using this script is a VIOLATION OF THE CYBER PATRIOT RULES. You have been warned.

BE CAREFULL not to run this on something that you DIDN'T INTENDED to mess with/make use of the script on. (This is mainly directed towards devs)

Run by running:

```
sudo bash ./start.sh [options]
```

Get help by running:

```
bash ./start.sh -h
```

To devs looking to PR the project:

NO AI SLOP CODE!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

I do NOT want to fix your sloppy ai code. Do not try and PR with it pls thx.


TODO: (in general order of importance)

 1. IMPORTANT!!: switch the userCheck process to have check for admins and a seperate one for normalUsers to ensure that only the proper people have admin

 2. check status of Uncomplicated Firewall Protection

 3. block chromium popups and redirects

 4. check if users should be requested to change password on next login

 5. un-admin users that shouldn't have it

 6. auto disable guest accounts 

 7. check system updates (if user requests it)

 8. check SSH

 9. auto fix insecure passwords //might have to be done manually lest a person need to enter all user passwords manually
 
 10. check running/not running system services

 11. create system restore point

 12. fill out help file

 13. add dev contribution rules/info

 14. Split files so everything isnt in just start.sh


DONE:

 ~~remove unauthorized accounts~~
 
 ~~add program options with flags~~ 
