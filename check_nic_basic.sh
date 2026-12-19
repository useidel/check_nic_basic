#!/bin/sh
# check_nic_basic plugin for Nagios
# Written by Udo Seidel
#
# Description:
#
# This plugin will perform 2 basic checks for a given NIC
#
# 
MYNIC=""
MYIP=""
IFOUTPUT=""

# Nagios may run plugins with a minimal PATH, ifconfig often lives in /sbin
PATH="$PATH:/sbin:/usr/sbin"
export PATH

# Nagios return codes
STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3
STATE_DEPENDENT=4

EXITSTATUS=$STATE_UNKNOWN #default


PROGNAME=`basename "$0"`

print_usage() {
	echo 
	echo " This plugin will perform 2 basic checks of a given NIC."
	echo 
	echo 
	echo " Usage: $PROGNAME -h | -n <NIC>"
	echo
	echo "   -n: NIC"
	echo "   -h: print this help"
	echo 
}

if [ "$#" -lt 1 ]; then
	print_usage
	EXITSTATUS=$STATE_UNKNOWN
	exit $EXITSTATUS
fi

check_nic()
{
command -v ifconfig > /dev/null 2>&1
if [ "$?" -ne 0 ]; then
	echo "UNKNOWN - ifconfig command not found"
	EXITSTATUS=$STATE_UNKNOWN
	exit $EXITSTATUS
fi
IFOUTPUT=`ifconfig "$1" 2>/dev/null`
if [ "$?" -ne 0 ]; then
	echo "CRITICAL - Interface $1 not found"
	EXITSTATUS=$STATE_CRITICAL
	exit $EXITSTATUS
else
	echo "$IFOUTPUT" | grep -w UP > /dev/null 2>&1
	if [ "$?" -ne 0 ]; then
		echo "CRITICAL - Interface $1 is not up"
		EXITSTATUS=$STATE_CRITICAL
		exit $EXITSTATUS
	fi
	echo "$IFOUTPUT" | grep -v inet6 | grep inet > /dev/null 2>&1
	if [ "$?" -ne 0 ]; then
		echo "WARNING - Interface $1 has no valid IP address"
		EXITSTATUS=$STATE_WARNING
		exit $EXITSTATUS
	else
		MYIP=`echo "$IFOUTPUT" | grep -v inet6 | grep inet | awk '{print $2}'`
		echo "OK - Interface $1 is available and has IP address $MYIP"
		EXITSTATUS=$STATE_OK
		exit $EXITSTATUS
	fi
fi
}

while getopts "hn:" OPT
do		
	case "$OPT" in
	h)
		print_usage
		exit $STATE_UNKNOWN
		;;
	n)
		MYNIC="$OPTARG"
		;;
	*)
		print_usage
		exit $STATE_UNKNOWN
		;;
	esac
done

if [ -z "$MYNIC" ]; then
	print_usage
	exit $STATE_UNKNOWN
fi

check_nic "$MYNIC"
exit $EXITSTATUS
