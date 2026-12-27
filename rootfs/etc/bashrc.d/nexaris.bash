#!/bin/bash
{
	#////////////////////////////////////
	# Nexaris bash init script
	#
	#////////////////////////////////////
	# Created by MichaIng / micha@dietpi.com / nexaris.com
	#
	#////////////////////////////////////
	#
	# Info:
	# - Location: /etc/bashrc.d/nexaris.bash
	# - Sourced by all interactive bash shells from: /etc/bash.bashrc
	# - Prepares shell for Nexaris and runs autostarts on /dev/tty1
	#////////////////////////////////////

	# Failsafe: Never load this script in non-interactive shells, e.g. SFTP, SCP or rsync
	[[ -t 0 && $- == *'i'* ]] || return 0

	# Nexaris-Globals: nexaris-* aliases, G_* functions and variables
	. /boot/nexaris/func/nexaris-globals || { echo -e '[\e[31mFAILED\e[0m] Nexaris-Login | Failed to load Nexaris-Globals. Skipping Nexaris login scripts...' >&2; return 1; }

	# Aliases
	# - sudo alias that allows running other aliases with "sudo": https://github.com/nexaris-os/nexaris/issues/424
	alias sudo='sudo '
	# - Nexaris programs
	alias nexaris='/boot/nexaris/nexaris-launcher'
	alias nexaris-autostart='/boot/nexaris/nexaris-autostart'
	alias nexaris-backup='/boot/nexaris/nexaris-backup'
	alias nexaris-banner='/boot/nexaris/func/nexaris-banner'
	alias nexaris-benchmark='/boot/nexaris/nexaris-benchmark'
	alias nexaris-bugreport='/boot/nexaris/nexaris-bugreport'
	alias nexaris-cleaner='/boot/nexaris/nexaris-cleaner'
	alias nexaris-cloudshell='/boot/nexaris/nexaris-cloudshell'
	alias nexaris-config='/boot/nexaris/nexaris-config'
	alias nexaris-cron='/boot/nexaris/nexaris-cron'
	alias nexaris-ddns='/boot/nexaris/nexaris-ddns'
	alias nexaris-display='/boot/nexaris/nexaris-display'
	alias nexaris-drive_manager='/boot/nexaris/nexaris-drive_manager'
	alias nexaris-explorer='/boot/nexaris/nexaris-explorer'
	alias nexaris-fan_control='/boot/nexaris/nexaris-fan_control'
	alias nexaris-justboom='/boot/nexaris/misc/nexaris-justboom'
	alias nexaris-launcher='/boot/nexaris/nexaris-launcher'
	alias nexaris-led_control='/boot/nexaris/nexaris-led_control'
	alias nexaris-letsencrypt='/boot/nexaris/nexaris-letsencrypt'
	alias nexaris-logclear='/boot/nexaris/func/nexaris-logclear'
	alias nexaris-morsecode='/boot/nexaris/nexaris-morsecode'
	alias nexaris-network='/boot/nexaris/nexaris-network'
	alias nexaris-optimal_mtu='/boot/nexaris/func/nexaris-optimal_mtu'
	alias nexaris-services='/boot/nexaris/nexaris-services'
	alias nexaris-software='/boot/nexaris/nexaris-software'
	alias nexaris-survey='/boot/nexaris/nexaris-survey'
	alias nexaris-sync='/boot/nexaris/nexaris-sync'
	alias nexaris-update='/boot/nexaris/nexaris-update'
	alias nexaris-vpn='/boot/nexaris/nexaris-vpn'
	alias nexaris-wifidb='/boot/nexaris/func/nexaris-wifidb'
	alias nexaris-wireguard='/boot/nexaris/nexaris-wireguard'
	alias cpu='/boot/nexaris/nexaris-cpuinfo'
	# - Optional Nexaris software aliases
	[[ -d '/mnt/nexaris_userdata/sonarr' || -d '/mnt/nexaris_userdata/radarr' || -d '/mnt/nexaris_userdata/lidarr' || -d '/mnt/nexaris_userdata/prowlarr' ]] && alias nexaris-servarr_to_ram='/boot/nexaris/nexaris-servarr_to_ram'
	command -v kodi > /dev/null && alias startkodi='kodi --standalone'
	[[ -f '/usr/games/opentyrian/run' ]] && alias opentyrian='/usr/games/opentyrian/run'
	[[ -f '/mnt/nexaris_userdata/dxx-rebirth/run.sh' ]] && alias dxx-rebirth='/mnt/nexaris_userdata/dxx-rebirth/run.sh'
	[[ -f '/var/www/nextcloud/occ' ]] && alias occ='sudo -u www-data php /var/www/nextcloud/occ' && alias ncc=occ
	# - 1337 moments ;)
	alias 1337='echo "Indeed, you are =)"'

	# Tab completion: Do not duplicate characters after the cursor which match the completion, e.g. "foo<cursor>bar<tab>" now gives "foobarbaz" instead of "foobarbazbar"
	bind 'set skip-completed-text on'

	# "G_NEXARIS-NOTIFY -2 message" starts a process animation. If scripts fail to kill the animation, e.g. cancelled by user, terminal bash prompt has to do it as last resort.
	[[ $PROMPT_COMMAND == *'nexaris-process.pid'* ]] || PROMPT_COMMAND="[[ -w '/tmp/nexaris-process.pid' ]] && rm -f /tmp/nexaris-process.pid &> /dev/null && echo -ne '\r\e[J'; $PROMPT_COMMAND"

	# Workaround if SSH client overrides locale with "POSIX" fallback: https://github.com/nexaris-os/nexaris/issues/1540#issuecomment-367066178
	if [[ ${LC_ALL:-${LANG:-POSIX}} == 'POSIX' ]]
	then
		current_locale=$(sed -n '/^[[:blank:]]*AUTO_SETUP_LOCALE=/{s/^[^=]*=//p;q}' /boot/nexaris.txt)
		export LC_ALL=${current_locale:=C.UTF-8} LANG=$current_locale
		unset -v current_locale
	fi

	# Workaround if SSH client sets an unsupported $TERM string: https://github.com/nexaris-os/nexaris/issues/2034
	term="/${TERM::1}/$TERM"
	if [[ $SSH_TTY && ! -f /lib/terminfo$term && ! -f /usr/share/terminfo$term && ! -f ~/.terminfo$term && ! -f /etc/terminfo$term ]]
	then
		TERM_old=$TERM
		export TERM='xterm'
		[[ $TERM_old == *'256'* ]] && TERM+='-256color'

		G_WHIP_MENU_ARRAY=('0' 'Ignore for now, I will change the SSH clients terminal.')
		ncurses_term=
		if ! dpkg-query -s ncurses-term &> /dev/null
		then
			ncurses_term=' or install the "ncurses-term" APT package, which enables broader terminal support'
			G_WHIP_MENU_ARRAY+=('1' 'Install "ncurses-term" now to enable broader terminal support.')
			G_WHIP_DEFAULT_ITEM=1
		fi

		if G_PROGRAM_NAME='Unsupported SSH client terminal' G_WHIP_MENU "[WARNING] Your SSH client passed an unsupported terminal: TERM=$TERM_old
\nAs a workaround, we fooled the server by setting TERM=$TERM. This is not the cleanest solution as commands may use control sequences which are not supported by the current terminal.
\nPlease change your SSH clients terminal, respectively the passed \$TERM string$ncurses_term." && (( $G_WHIP_RETURNED_VALUE ))
		then
			if (( $UID ))
			then
				G_SUDO G_AGI ncurses-term
			else
				G_AGI ncurses-term
			fi
		fi
		unset -v TERM_old ncurses_term
	fi
	unset -v term

	# Nexaris-Login: First run setup, autostarts and login banner
	# - Prevent call if $G_NEXARIS_LOGIN has been set. E.g. when shell is called as subshell of G_EXEC or nexaris-login itself, we don't want autostart programs to be launched.
	[[ $G_NEXARIS_LOGIN ]] || /boot/nexaris/nexaris-login
}
