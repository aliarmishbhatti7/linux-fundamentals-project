# Ali Armish: step by step guide (Roman Urdu)
Har step par screenshot lein. `PUBLIC_IP` ki jagah apne server ka IP likhein.
[PowerShell] = aap ka laptop. [Server] = SSH ke baad Ubuntu.

## Step 0: AWS account (aaj hi banayein, activation mein 24 ghante tak lag sakte hain)
1. https://aws.amazon.com/free par "Create an AWS account".
2. Apna email, naam "Ali Armish", password, phone OTP. Card maanga ja sakta hai. Free plan chunein.
3. EC2 console na mile ya account atak jaye to instructor ko foran batayein (project page 6: doosri Ubuntu VM allow ho sakti hai).
Password, OTP, card ya .pem file kisi ko na bhejein.

## Step 1: Server (R1)
EC2 > Launch instance: Name `ali-portfolio`, Ubuntu Server LTS, "Free tier eligible" type,
Key pair `ali-key` (.pem download). Security group: SSH = **My IP**, HTTP = Anywhere. Aur koi port nahi.

[PowerShell] Downloads folder mein:

    icacls .\ali-key.pem /inheritance:r
    icacls .\ali-key.pem /grant:r "$($env:USERNAME):(R)"
    ssh -i .\ali-key.pem ubuntu@PUBLIC_IP

Project `ls -l` mein 400 maangta hai. WSL (Ubuntu) mein:

    mkdir -p ~/.ssh && cp /mnt/c/Users/WINDOWS_NAME/Downloads/ali-key.pem ~/.ssh/
    chmod 400 ~/.ssh/ali-key.pem && ls -l ~/.ssh/ali-key.pem

## Step 2: Files upload aur Docker (R2)
Pehle zip extract karein, VS Code mein folder kholein, contact.html mein apna GitHub username likhein.

[PowerShell] jis folder mein project folder aur key hain:

    scp -i .\ali-key.pem -r .\linux-fundamentals-project-70181285 ubuntu@PUBLIC_IP:~/project

[Server]

    sudo apt update && sudo apt upgrade -y
    sudo apt install -y docker.io git curl unattended-upgrades lynis
    sudo systemctl enable --now docker
    sudo usermod -aG docker ubuntu
    exit

Dobara SSH karein, phir:

    cd ~/project
    sed -i 's/\r$//' scripts/*.sh
    chmod 750 scripts/*.sh
    ./scripts/deploy.sh
    docker images
    docker ps
    curl -I http://localhost

Browser aur phone par `http://PUBLIC_IP` kholein.

## Step 3: Hardening (R4), isi tarteeb se
1. Updates:

        sudo dpkg-reconfigure -plow unattended-upgrades     # Yes chunein
        apt list --upgradable
        cat /etc/apt/apt.conf.d/20auto-upgrades

2. SSH. **Ek doosri PowerShell window mein login khula rakhein.**

        printf 'PermitRootLogin no\nPasswordAuthentication no\n' | sudo tee /etc/ssh/sshd_config.d/00-hardening.conf
        sudo sshd -t && sudo systemctl reload ssh
        sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication'

    Teesri window se login test karein.
3. Firewall (SSH allow PEHLE):

        sudo ufw default deny incoming
        sudo ufw default allow outgoing
        sudo ufw allow OpenSSH
        sudo ufw allow 80/tcp
        sudo ufw enable
        sudo ufw status verbose

4. Ports: `sudo ss -tulpn` aur `docker ps`
5. Services (pehle aur baad ki list save karein):

        systemctl list-units --type=service --state=running > evidence/services-before.txt
        sudo systemctl disable --now ModemManager    # server mein modem nahi hota; list mein ho to hi chalayein
        sudo apt purge -y telnet ftp && sudo apt autoremove -y
        systemctl list-units --type=service --state=running > evidence/services-after.txt

    Report mein likhein kya hataya aur kyun.
6. Login monitoring. Test ke liye [PowerShell]: `ssh wronguser@PUBLIC_IP` (fail hoga). Phir [Server]:

        sudo journalctl -u ssh | grep -E 'Failed|Invalid user' | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -nr

7. Least privilege: `ls -l scripts`, `cat .gitignore .dockerignore`
8. Lynis:

        sudo lynis audit system
        sudo grep 'Hardening index' /var/log/lynis.log

    Ek SSH suggestion apply karein, maslan (agar Lynis ne di ho):

        echo 'MaxAuthTries 3' | sudo tee -a /etc/ssh/sshd_config.d/00-hardening.conf
        sudo sshd -t && sudo systemctl reload ssh

    Audit dobara chala kar pehle aur baad ka index note karein.

## Step 4: Scripts aur cron (R3)

    ./scripts/healthcheck.sh; echo $?      # 0
    docker stop mysite
    ./scripts/healthcheck.sh; echo $?      # 1
    docker start mysite
    ./scripts/backup.sh; ls -l ~/backups
    mkdir -p ~/logs
    crontab -e

README wali do cron lines paste karein. 5 minute baad:

    crontab -l
    cat ~/logs/health.log ~/logs/cron-health.log
    ./scripts/collect-evidence.sh

Backup cron 02:00 server time (aam tor par UTC) par chalta hai.

## Step 5: GitHub (R5)
Repo `linux-fundamentals-project-70181285` banayein aur instructor ke sath share karein.
[PowerShell] project folder mein, har commit alag:

    git init
    git add .gitignore .gitattributes README.md ; git commit -m "Add README and ignore rules"
    git add site ; git commit -m "Add portfolio pages"
    git add Dockerfile .dockerignore ; git commit -m "Add Docker setup"
    git add scripts ; git commit -m "Add deploy, health check and backup scripts"
    git add GUIDE_ROMAN_URDU.md ; git commit -m "Add setup notes"
    git branch -M main
    git remote add origin https://github.com/YOUR_GITHUB_USERNAME/linux-fundamentals-project-70181285.git
    git push -u origin main

Project "commits spread over the week" kehta hai. Dates fake na karein.
Server se evidence laptop par lane ke liye:

    scp -i ..\ali-key.pem -r ubuntu@PUBLIC_IP:~/project/evidence .
    git add evidence ; git commit -m "Add server evidence"; git push

## Step 6: Report aur submit
Report .docx mein screenshots lagayein > Save As PDF: `70181285_project_report.pdf` > SLATE par submit, repo link aur Public IP ke sath.
Viva tak server chalta rahe; baad mein instance terminate karein.

## Viva ke liye
- Image vs container? Image template hai, container us ki chalti hui copy.
- `-p 80:80`? Server ka port 80 container ke port 80 se jurta hai.
- UFW ke sath Docker ka masla? Docker publish kiye ports UFW ko bypass kar sakte hain, is liye sirf 80 publish kiya.
- `chmod 750`? Owner sab, group read/execute, baqi kuch nahi.
- `*/5 * * * *`? Har 5 minute. `0 2 * * *`? Roz raat 2 baje.
- `$?`? Pichli command ka exit code, 0 = kamyabi.
- `>` / `>>` / `2>&1`? Overwrite / append / error ko output ke sath bhejna.
- Password login band kyun? Brute force se bachne ke liye; sirf key chalti hai.
- Live change: about.html edit karein, `./scripts/deploy.sh 1.1`.
