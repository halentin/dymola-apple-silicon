# Dymola on Apple Silicon
Inspired by this [repo](https://github.com/YangyangFu/docker-dymola) i cooked up a solution to run Dymola on Apple Silicon Macs using a Docker container, x86-Emulation and display forwarding with XQuartz. Those are necessary because there are no official MacOS or ARM builds of Dymola. 

Performance is decent, tested on M4-MacBook running MacOS 26.2.

## Building the container
- Place the `linux_x86_64` folder from the Dymola Installer in `./installer/`. 
- Place the license file in `./license/dymola.lic`
- Install Docker Desktop
- build container using `docker build --platform linux/amd64  --no-cache --rm -t dymola .`

## Install XQuartz for display forwarding
```
brew install --cask xquartz
```
## Enable remote connection from X11
Ensure that "Allow connections from network clients" is on in XQuartz security settings.

## Run container with display forwarding
```
open -a XQuartz
xhost + $(hostname)
docker run --rm \
  -e DISPLAY=host.docker.internal:0 \
  -v  <Local Directory>:/home/developer/dymola_host
  dymola:latest dymola
```
## Problems
### `rosetta error: could not find free space for allocation size 3fffff8001000`
You can try to increase memory in docker settings, switch virtualization framework to Docker VMM (Docker Desktop->Settings->General->Virtual Machine Options) or disable Rosetta. Might have performance drawbacks.
### Can´t move window, window becomes black when maximising or resizing. 
This is because Dymola supresses the OS-Default navigation bar and shows its own nav-bar on the main window. Resizing and maximising seems to not reliably update the view in XQuartz, but resizing again or clicking on the (invisible) maximise button repeatedly seems to fix this. If you know a way to force dymola to use the default navigation bar, let me know!
    