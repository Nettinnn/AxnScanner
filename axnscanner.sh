#!/bin/bash

# CORES
red="\e[31m"
green="\e[32m"
yellow="\e[33m"
blue="\e[34m"
reset="\e[0m"

# BANNER
echo -e "$red"
echo "    █████╗ ██╗  ██╗███╗   ██╗"
echo "   ██╔══██╗╚██╗██╔╝████╗  ██║"
echo "   ███████║ ╚███╔╝ ██╔██╗ ██║"
echo "   ██╔══██║ ██╔██╗ ██║╚██╗██║"
echo "   ██║  ██║██╔╝ ██╗██║ ╚████║"
echo "   ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝"
echo ""
echo "      AXN Malware Scanner"
echo -e "$reset"

# VERIFICA ARGUMENTOS
if [ "$1" == "" ] || [ "$2" == "" ] || [ "$3" == "" ]
then
    echo -e "${yellow}Modo de uso:${reset}"
    echo "./axnscanner.sh REDE \"SEQUENCIA\" PORTA"
    echo ""
    echo -e "${yellow}Exemplo:${reset}"
    echo "./axnscanner.sh 172.16.1.0/24 \"13 37 30000 3000\" 1337"
    echo ""
    exit 1
fi

rede=$1
sequencia=$2
porta=$3

echo -e "${blue}[+] Rede alvo:${reset} $rede"
echo -e "${blue}[+] Sequencia:${reset} $sequencia"
echo -e "${blue}[+] Porta malware:${reset} $porta"
echo ""

echo -e "${yellow}[+] Descobrindo hosts ativos...${reset}"

hosts=$(nmap -sn $rede | grep "Nmap scan report" | awk '{print $5}')

echo ""

for ip in $hosts
do
    echo -e "${blue}[+] Testando host:${reset} $ip"

    # PORT KNOCKING
    for knock in $sequencia
    do
        hping3 -S -p $knock -c 1 $ip &>/dev/null
    done

    sleep 2

    # TESTA PORTA FINAL
    resultado=$(nmap -p $porta -Pn $ip | grep "$porta/tcp open")

    if [ "$resultado" != "" ]
    then
        echo ""
        echo -e "${green}#################################"
        echo " HOST INFECTADO ENCONTRADO!"
        echo " IP: $ip"
        echo " Porta $porta aberta!"
        echo -e "#################################${reset}"
        echo ""

        echo -e "${yellow}[+] Resposta do servidor:${reset}"
        curl -s http://$ip:$porta
        echo ""

        exit
    fi

done

echo ""
echo -e "${red}[!] Nenhum host infectado encontrado.${reset}"
