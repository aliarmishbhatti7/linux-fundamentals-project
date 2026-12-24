# Portfolio on AWS (Ali Armish, 70181285)
Static portfolio served by nginx in Docker on an Ubuntu EC2 server.

## Build and run
    docker build -t mysite:1.0 .
    docker run -d --name mysite --restart unless-stopped -p 80:80 mysite:1.0

## Deploy on EC2
1. Launch Ubuntu LTS; security group: 22 from your IP only, 80 from anywhere.
2. `sudo apt update && sudo apt install -y docker.io git`
3. `sudo systemctl enable --now docker && sudo usermod -aG docker ubuntu`, then log in again.
4. Copy or clone this folder to `~/linux-fundamentals-project`, then `chmod 750 scripts/*.sh && ./scripts/deploy.sh`
5. Add the cron jobs (`crontab -e`):

        */5 * * * * /home/ubuntu/linux-fundamentals-project/scripts/healthcheck.sh >> /home/ubuntu/logs/cron-health.log 2>&1
        0 2 * * * /home/ubuntu/linux-fundamentals-project/scripts/backup.sh >> /home/ubuntu/logs/backup.log 2>&1

## Hardening measures
Automatic security updates; no root or password SSH login; UFW (22, 80 only);
only port 80 published; unused services disabled; login monitoring;
least privilege (key 400, scripts 750, no secrets); Lynis audit.
