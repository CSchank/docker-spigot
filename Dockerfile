# nimmis/ubuntu is no longer updated (last version is 20.04), so only its
# startup files (my_init, supervisor config, timezone setup) are used here
FROM nimmis/ubuntu:20.04 AS init

FROM ubuntu:26.04

LABEL maintainer="nimmis <kjell.havneskold@gmail.com>"

# SPIGOT_HOME         default directory for SPIGOT-server
# SPIGOT_VER          default minecraft version to compile
# SPIGOT_AUTORESTART  set to yes to restart if minecraft stop command is executed
ENV SPIGOT_HOME=/minecraft \
    SPIGOT_VER=latest \
    SPIGOT_AUTORESTART=yes \
    MC_MAXMEM= \
    MC_MINMEM= \
    OTHER_JAVA_OPS= \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8

# disable interactive functions
ENV DEBIAN_FRONTEND=noninteractive

# set default java environment variable
ENV JAVA_HOME=/usr/lib/jvm/default-jvm \
    PATH=${PATH}:/usr/lib/jvm/default-jvm/bin/

ENV HOME=/root
WORKDIR /root

RUN apt-get update && \
    apt-get -y dist-upgrade && \
    # tzdata-legacy has the older timezone names, like US/Eastern
    apt-get install -y --no-install-recommends \
      ca-certificates cron curl git gnupg jq less locales logrotate nano \
      patch procps psmisc python3 supervisor syslog-ng-core tzdata \
      tzdata-legacy unzip vim wget zip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* && \
    # Solution of UTF-8 support in docker
    # Reference: https://stackoverflow.com/a/28406007
    sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen && \
    # there is no systemd in the container, so log through /dev/log
    sed -i -E 's/^(\s*)system\(\);/\1unix-stream("\/dev\/log");/' /etc/syslog-ng/syslog-ng.conf && \
    # must be a real file, set_tz would write through a link into zoneinfo
    rm -f /etc/localtime && cp /usr/share/zoneinfo/Etc/UTC /etc/localtime && \
    # minecraft must have UID 1000 to match existing volumes, ubuntu has it
    userdel -r ubuntu && \
    useradd -u 1000 -s /bin/bash -d /minecraft -m minecraft && \
    # used by my_init
    mkdir -p /etc/BUILDS /etc/container_environment /etc/workaround-docker-2267 && \
    touch /var/log/startup.log && chmod 666 /var/log/startup.log

# after the packages, to replace the supervisor package's own config
COPY --from=init /my_init /my_service /
COPY --from=init /usr/local/bin/set_tz /usr/local/bin/
COPY --from=init /etc/my_runonce /etc/my_runonce
COPY --from=init /etc/supervisor /etc/supervisor

# add extra files needed
COPY rootfs /

# the old startup scripts call python, which is only python3 on newer versions,
# and python now warns about the unescaped regex
RUN sed -i '1s|/usr/bin/python\b|/usr/bin/python3|' /my_init /my_service && \
    sed -i "s/re.sub('/re.sub(r'/" /my_init && \
    # check that it can start
    /my_init --help > /dev/null && \
    # Make info file about this build
    printf "Build of cschank/spigot:latest, date: %s\n" "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" > /etc/BUILDS/spigot && \
    # install default jdk for the platform the image is built for
    mkdir -p /usr/lib/jvm && \
    /usr/local/bin/set_java_ver 17 && \
    ln -s /usr/lib/jvm/default-jvm/bin/java /usr/bin/java

# expose minecraft port
EXPOSE 25565

CMD ["/my_init"]
