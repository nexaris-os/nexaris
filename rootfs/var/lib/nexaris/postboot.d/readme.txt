# /var/lib/nexaris/postboot.d is implemented by Nexaris and allows to run scripts at the end of the boot process:
# - /etc/systemd/system/nexaris-postboot.service => /boot/nexaris/postboot => /var/lib/nexaris/postboot.d/*
# There are nearly no restrictions about file names and permissions:
# - All files (besides this "readme.txt" and dot files ".filename") are executed as root user.
# - Execute permissions are automatically added.
# NB: This delays the login prompt by the time the script takes, hence it must not be used for long-term processes, but only for oneshot tasks.
