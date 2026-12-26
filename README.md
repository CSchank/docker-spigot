## Minecraft server SPIGOT on Ubuntu 26.04 with Java (Eclipse Adoptium) 8/16/17/21/25

![](https://img.shields.io/docker/pulls/cschank/spigot?style=flat-square)


**NOW works with Minecraft 26.x**

The image now runs on Ubuntu 26.04 LTS and finds out by itself which Java version each version of Minecraft needs. If you already have a server running, please make a backup of your minecraft directory before you update.

Java bug on version 1.17 with 1 core add **-e OTHER_JAVA_OPS=-Djava.util.concurrent.ForkJoinPool.common.parallelism=1** as workaround

This Docker image builds and runs the Spigot version of minecraft. 

If the spigot.jar is not found in the Minecraft directory the system pulls down BuildTools and builds a new spigot.jar from the selected
Minecraft version, or the latest one if you have not selected any.

Each time the container is started it checks for the file /minecraft/spigot.jar, if the file is missing a build of spigot.jar is started.

The spigot daemon is started with supervisord, the init-process comes from the nimmis Ubuntu container, for a more detailed description of it see [nimmis/ubuntu](https://hub.docker.com/r/nimmis/ubuntu/)

This started as a fork of [nimmis/docker-spigot](https://github.com/nimmis/docker-spigot) but has changed a lot since then, so please report problems [here](https://github.com/CSchank/docker-spigot/issues) and not to nimmis. All credit for the original goes to nimmis.

What's new is

- Support for the new Minecraft version numbers, 26.1 and later
- Runs on both x64 (amd64) and 64-bit ARM (arm64) machines, like Apple Silicon and Raspberry Pi 4/5 with a 64-bit OS
- Based on Ubuntu 26.04 LTS
- Looks up the Java version needed for each MC version, downloads it if needed
- Tries again if a build of Spigot fails, for example when a download server is busy
- Keeps the version you already have if a new one can't be built

## Minecraft and Java versions

You don't need to select a Java version, the container does it for you. This is what will be used:

| Minecraft | Java |
|---|---|
| 1.8 - 1.16 | 8 |
| 1.17 | 16 |
| 1.18 - 1.20.4 | 17 |
| 1.20.5 - 1.21.x | 21 |
| 26.x | 25 |

These versions are tested on both x64 and ARM when the image is changed: 1.8.8, 1.12.2, 1.16.5, 1.17.1, 1.18.2, 1.20.4, 1.20.6, 1.21.11, 26.1 and latest. Other versions should work too, but the oldest ones are at your own risk.

## Why not a precompiled version of spigot is included

Due to legal reasons you can build it yourself but you can't redistribute the finished jar file.

## Starting the container

To run the latest stable version of this docker image run

	docker run -d -p 25565:25565 -e EULA=true cschank/spigot

Docker selects the right image for
your machine, the command is the same on x64 and ARM.

the parameter

	-e EULA=true

is because Mojang requires the end user to accept their EULA, located at
https://aka.ms/MinecraftEULA, to be able to start the server.

the parameter

	-p 25565:25565

specifies on which external port the internal 25565 should be connected, in this case the same.
If you only type -p 25565 it will connect to a random port on the machine.

## Giving the container a name

To make it easier to handle you container you can give it a name instead of the long
number that's normally given to it, add a

	--name spigot

to the run command to give it the name spigot, then you can start it easier with

	docker start spigot
	docker stop spigot

## First time run

This will take somewhere between 3 and 10 minutes depending on computer and network speed. It will pull down
the selected version on BuildTools and build a spigot.jar from the selected minecraft version.
This is done in numerous steps so be patient. 

You can follow the output from the compilation with this command (assuming that you gave the container
the name spigot)

	docker logs -f spigot
	*** open logfile
	*** Run files in /etc/my_runonce/
	*** Running /etc/my_runonce/00_dump_info.sh...
	Build of cschank/spigot:latest, date: 2026-12-26T22:50:32Z
	*** Running /etc/my_runonce/50_set_timezone...
	timezone not set, trying to autodetect
	external ip is 20.221.***.***
	timezone should be America/Chicago
	setting timezone to America/Chicago
	*** Running /etc/my_runonce/90_autorestart...
	*** Run files in /etc/my_runalways/
	*** Running /etc/my_runalways/00_minecraft_owner...
	*** Running /etc/my_runalways/10_set_mc_version...
	*** Running /etc/my_runalways/50_do_build_spigot...
	checking 26.1
	Setting version to 26.1
	Minecraft 26.1 uses java 25
	Downloading JDK 25
	set java version to 25
	Building spigot version (26.1) jar file, be patient (attempt 1 of 4)

Once the compilation completes the server will start and you will see something like

	Success! Everything completed successfully. Copying final .jar files now.
	Copying spigot-26.1.2-R0.1-SNAPSHOT-bootstrap.jar to /build-mc/spigot-26.1.2.jar
	  - Saved as ./spigot-26.1.2.jar
	Successful build of spigot version 26.1
	Setting 26.1 as current spigot version
	*** Running /etc/my_runalways/85_fix_startsh...
	start.sh missing, creating link for /minecraft/start.sh
	*** Running /etc/my_runalways/90_eula...
	*** Booting supervisor daemon...
	*** Supervisor started as PID 627
	*** Started processes via Supervisor......
	crond                            RUNNING   pid 628, uptime 0:00:04
	spigot                           RUNNING   pid 629, uptime 0:00:04
	syslog-ng                        RUNNING   pid 630, uptime 0:00:04

you can then exit from the log with CTRL-C

### If the build fails

The build downloads a lot of files from other servers and sometimes one of them is busy. If a build fails it will
wait a while and try again, up to 4 times. If it still doesn't work you will see

	BUILD FAILED: spigot version 26.1 could not be built, see the errors above

The container will keep the version it already had, if there was one. To try again restart the container

	docker restart spigot

### Selecting version to compile

You can now change the Minecraft version after you started the container the first time.

#### defining version on first start

If you don't specify a version the latest version will be used. If you want a specific version you can specify it by adding

	-e SPIGOT_VER=<version>

where &lt;version&gt; is the version you would like to use, to build it with version 1.21.11 add

	-e SPIGOT_VER=1.21.11

to the `docker run` line.

If you already have a compiled version linked in the minecraft directory and want to keep using that one, leave the version empty

	-e SPIGOT_VER=

#### Change version in a running container

There is a command to change minecraft version in a running container

	docker exec -it spigot set_mc_ver <version>

when the command is executed it will check if there is a compiled version already in the minecraft folder, if not it will build it.

It first stops the running minecraft, changes java version if needed (download if missing), compiles a new spigot if needed and then starts Minecraft again.

The next time the container is started it will go back to the version in SPIGOT_VER (or latest if you didn't specify any). To keep the new version, create the container again with the new version in SPIGOT_VER.

It is not recommended to downgrade version as the world-information is not backwards compatible.

#### Updating latest

When you use latest, spigot is built the first time and then the same file is used every time the container is started. To get a newer version make a backup of your minecraft directory, remove the old file and restart the container

	docker exec spigot rm /minecraft/spigot-latest.jar
	docker restart spigot

#### Versions available

Please check
the web page for [BuildTools](https://www.spigotmc.org/wiki/buildtools/#versions) to get the latest information. 

### Setup memory to use

There are two environment variables to set maximum and initial memory for spigot.

#### MC_MAXMEM

Sets the maximum memory to use &lt;size&gt;m for MB or &lt;size&gt;g for GB, defaulting to 1 GB. For a server with some players or plugins you will probably need more. To set the maximum memory to 2 GB add this environment variable

    -e MC_MAXMEM=2g

#### MC_MINMEM

Sets the initial memory reservation used, use &lt;size&gt;m for MB or &lt;size&gt;g for GB, if this parameter is not set, it is set to MC_MAXMEM. To set the initial size to 512 MB

    -e MC_MINMEM=512m


#### SPIGOT_AUTORESTART

This variable controls the behavior of the container when the **stop** command is issued inside minecraft

	-e SPIGOT_AUTORESTART=yes
   
Which is the default behavior and does not need to be specified, the minecraft server will autostart if the **stop** command is issued.

	-e SPIGOT_AUTORESTART=no
	
If the **stop** command is issued the minecraft server will stay down until the container is restarted or the command **mc_start** is issued

#### OTHER_JAVA_OPS

Allows adding other Java options when starting minecraft

	-e OTHER_JAVA_OPS=

#### TIMEZONE

If the container has access to internet it will try to find out your timezone. To set it yourself add

	-e TIMEZONE=America/Toronto


## look at the last output from the spigot server

To get an output of the latest events from the spigot server type

	docker exec spigot mc_log

and you will see the last 10 lines from the output, this is what you will see after startup

	Abort with CTRL-C
	[13:02:15 INFO]: Zombie Aggressive Towards Villager: true
	[13:02:15 INFO]: Experience Merge Radius: 3.0
	[13:02:15 INFO]: Preparing start region for level 0 (Seed: 506255305130990210)
	[13:02:16 INFO]: Preparing spawn area: 22%
	[13:02:17 INFO]: Preparing spawn area: 99%
	[13:02:17 INFO]: Preparing start region for level 1 (Seed: 506255305130990210)
	[13:02:18 INFO]: Preparing spawn area: 95%
	[13:02:18 INFO]: Preparing start region for level 2 (Seed: 506255305130990210)
	[13:02:18 INFO]: Server permissions file permissions.yml is empty, ignoring it
	[13:02:18 INFO]: Done (3.650s)! For help, type "help" or "?"

It will continue to output everything from the console until you press CTRL-C 

## Sending commands to the server console

You don't need to have an interactive container to be able to send commands to the console. To send
a command to set the time to day you type

	docker exec spigot mc_send "time set day"

If this was the first command issued after a start the output should look like

	[13:02:15 INFO]: Zombie Aggressive Towards Villager: true
	[13:02:15 INFO]: Experience Merge Radius: 3.0
	[13:02:15 INFO]: Preparing start region for level 0 (Seed: 506255305130990210)
	[13:02:16 INFO]: Preparing spawn area: 22%
	[13:02:17 INFO]: Preparing spawn area: 99%
	[13:02:17 INFO]: Preparing start region for level 1 (Seed: 506255305130990210)
	[13:02:18 INFO]: Preparing spawn area: 95%
	[13:02:18 INFO]: Preparing start region for level 2 (Seed: 506255305130990210)
	[13:02:18 INFO]: Server permissions file permissions.yml is empty, ignoring it
	[13:02:18 INFO]: Done (3.650s)! For help, type "help" or "?"
	[13:12:35 INFO]: Set the time to 1000

It will continue to output everything from the console until you press CTRL-C

### Using the minecraft op command 

To make yourself operator in the game use **mc_send** command, for example give the user **myuser** op use the command.

	docker exec spigot mc_send op myuser

### Using the minecraft stop command

By default the Minecraft server will automatically restart on a **stop** inside the minecraft application. You can override this behavior by using

	-e SPIGOT_AUTORESTART=no

This will prevent the server automatically restarting and minecraft has to be started again with the **mc_start** command


## Starting and stopping the server

To stop the server but not the container do

	docker exec spigot mc_stop

To start it after being stopped do

	docker exec spigot mc_start

Finally to restart it do

	docker exec spigot mc_restart

## Stopping the container

When the container is stopped with the command

	docker stop spigot

the Spigot server is shutdown nicely with a console stop command to give it time to save everything before
stopping the container. If you look in the output from the server you will see something like

	[13:01:51 INFO]: Stopping the server
	[13:01:51 INFO]: Stopping server
	[13:01:51 INFO]: Saving players
	[13:01:51 INFO]: nimmis lost connection: Server closed
	[13:01:51 INFO]: nimmis left the game.
	[13:01:51 INFO]: Saving worlds
	[13:01:51 INFO]: Saving chunks for level 'world'/Overworld
	[13:01:51 INFO]: Saving chunks for level 'world_nether'/Nether
	[13:01:51 INFO]: Saving chunks for level 'world_the_end'/The End

## Having the Minecraft files on the host machine

If you delete the container all your files in Minecraft will be gone. To save them where it's
easier to edit and do a backup of the files you can attach a directory from the host machine
(where you run the docker command) and attach it to the local file system in the container.
The syntax for it is

	-v /host/path/to/dir:/container/path/to/dir

To attach the Minecraft directory in the container to directory /home/nimmis/mc-srv you add

	-v /home/nimmis/mc-srv:/minecraft

### Problems with external mounted volumes

When a external volume is mounted the UID of the owner of the volume may not match the UID of the minecraft user (1000). This can result in problems with write/read access to the files. 

To address this problem a check is done between UID of the owner of /minecraft and the UID of the user minecraft. If there is a mismatch the UID of the minecraft user is changed to match the UID of the directory.

If you don't want to do this and want to manually set the UID of the minecraft user there is a variable named SPIGOT_UID which defines the minecraft user UID, adding

	-e SPIGOT_UID=1132

sets the minecraft user UID to 1132.

This is useful on a NAS, where the files are often owned by another user. For example TrueNAS apps normally use UID 568.

## Other commands available to container

The syntax is

	docker exec -ti <spigot container name> <command> <parameters>

### command: get_mc_versions

The container has a list of the released minecraft versions. If you select a version that is not in the list, the list is updated automatically, so normally you don't need to do this. To update it yourself do

	docker exec -it spigot get_mc_versions

There is no output if everything went well.

### command: mc_status

To see if the spigot server is running do

	docker exec -it spigot mc_status

## Building the image yourself

Get the files from GitHub and build the image with

	docker build -t spigot .

then use **spigot** instead of **cschank/spigot** in the commands above.

### publishing with GitHub Actions

There is a GitHub Action that builds the image for x64 and ARM and publishes it to Docker Hub every time something is
added to the master branch. To use it in your own fork add these under Settings, Secrets and variables, Actions

- the secret **DOCKERHUB_USERNAME**, your Docker Hub username
- the secret **DOCKERHUB_TOKEN**, a Docker Hub access token with Read & Write access
- the variable **DOCKERHUB_IMAGE**, if you want another name than &lt;dockerhub user&gt;/spigot

## Old versions news

- Support for Minecraft version 1.20
- Possibility to change spigot versions in running containers
- Detects version if mc-directory already has a precompiled version active
- Support for legacy 1.8 (from 1.8.3) with java 8 (use at your own risk)
- Updated java version to 17 which is a LTS version
- Adopt moved to Eclipse Foundation and changed name to Adoptium
- Updated java version to 16 to compile minecraft 1.17
- Switched to Adopt OpenJDK
- Fix for problem introduced during fall of 2017 for both Windows 10 and MacOS versions of docker, failed to build new versions of spigot 
- Autodetection of timezone if container has access to internet
- adjust minecraft user UID to match mounted volume
- selectable memory size for the Java process
- selectable spigot version
- do a nice shutdown of the server when the docker stop command is issued
- docker accessible commands to 
   - start/stop/restart the spigot server
   - send console commands to the server
   - look at console output from the server

## Issues

If you have any problems with or questions about this image, please contact us by submitting a ticket through a [GitHub issue](https://github.com/CSchank/docker-spigot/issues "GitHub issue")

1. Look to see if someone already filled the bug, if not add a new one.
2. Add a good title and description with the following information.
 - if possible an copy of the output from **cat /etc/BUILDS/*** from inside the container
 - any logs relevant for the problem
 - how the container was started (flags, environment variables, mounted volumes etc)
 - any other information that can be helpful

## Contributing

You are invited to contribute new features, fixes, or updates, large or small; we are always thrilled to receive pull requests, and do our best to process them as fast as we can.

## Future features

- automatic backup
- plugins
- more....

