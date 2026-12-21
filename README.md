# Rock & fossil showcase on the Raspberry Pi

A one-time setup (about 15 minutes). It serves Evelyn's collection page from the Pi
and makes it reachable from anywhere through Tailscale Funnel, on its own port
(8443) so it won't touch the RSS feed.

On the Pi, videos play right in the page and photos of similar specimens load from
Wikimedia Commons.

## 1. Put the folder on the Pi

Copy this whole `rock-showcase` folder to the Pi's home folder, for example:

    scp -r rock-showcase pi@<pi-name>:~/

(Replace `pi` with the Pi's user name if it's different.)

## 2. Serve it on the Pi (local only)

    sudo cp ~/rock-showcase/rock-showcase.service /etc/systemd/system/
    sudo sed -i "s#/home/pi#$HOME#g; s#User=pi#User=$USER#" /etc/systemd/system/rock-showcase.service
    sudo systemctl daemon-reload
    sudo systemctl enable --now rock-showcase
    curl -s http://127.0.0.1:8080/ | head -n 3     # should print the start of the page

## 3. Share it through Tailscale Funnel

    sudo tailscale funnel --bg --https=8443 http://127.0.0.1:8080
    tailscale funnel status

If the command prints a link asking to enable Funnel for the tailnet, open it, approve,
and run the command again. The status line shows the public address, like
`https://<pi-name>.<tailnet>.ts.net:8443/`. That's the link to share.

To turn it off later:

    sudo tailscale funnel --https=8443 off

## 4. Nightly updates

Claude updates this repository every night around 2 AM Eastern. To have the Pi pick
that up, swap the copied folder for a clone of this repository (if the repository is
private, the Pi needs a deploy key or token with read access):

       sudo systemctl stop rock-showcase
       mv ~/rock-showcase ~/rock-showcase-old
       git clone https://github.com/christophermcampbell/rockhounding.git ~/rock-showcase
       sudo systemctl start rock-showcase

Then add the nightly job (3:30 AM, after Claude's update):

       crontab -e
       # add this line (3:30 AM every night):
       30 3 * * * /home/pi/rock-showcase/update.sh >> /home/pi/rock-showcase-update.log 2>&1

Live address: https://raspberrypi.tail1eadfd.ts.net:8443/

## Files

- `index.html` – the page
- `rocks.json` – the collection data
- `photos/` – Evelyn's photos
- `rock-showcase.service` – the small web server (Python's built-in one, local only)
- `update.sh` – nightly `git pull`
