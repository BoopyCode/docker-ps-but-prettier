#!/usr/bin/env bash
# Docker PS but Prettier - Because staring at docker ps should be fun, not a chore
# Warning: May cause jealousy among coworkers who still use vanilla docker ps

# Colors because black and white is for old movies and sad terminals
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color (not "No Comment", though we have plenty)

# The main event - where we pretend docker ps is actually readable
pretty_docker_ps() {
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                        Docker Containers - The Good Parts           ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    # Get the data, but make it fashion
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}\t{{.Image}}" | \
    while IFS= read -r line; do
        if [[ $line == *"NAMES"* ]]; then
            # Header row - make it pretty
            echo -e "${YELLOW}┌────────────────────┬──────────────────────────┬────────────────────┬────────────────────┐${NC}"
            echo -e "${YELLOW}│ ${GREEN}Container${YELLOW}         │ ${GREEN}Status${YELLOW}                  │ ${GREEN}Ports${YELLOW}             │ ${GREEN}Image${YELLOW}             │${NC}"
            echo -e "${YELLOW}├────────────────────┼──────────────────────────┼────────────────────┼────────────────────┤${NC}"
        elif [[ ! -z "$line" ]]; then
            # Data rows - color code by status
            IFS=$'\t' read -r name status ports image <<< "$line"
            
            # Choose color based on status (because feelings matter)
            if [[ $status == *"Up"* ]]; then
                status_color=$GREEN
            elif [[ $status == *"Exited"* ]]; then
                status_color=$RED
            else
                status_color=$YELLOW
            fi
            
            # Truncate long names because nobody needs 50 characters of container shame
            name_short=$(echo "$name" | cut -c1-18)
            status_short=$(echo "$status" | cut -c1-24)
            ports_short=$(echo "$ports" | cut -c1-18)
            image_short=$(echo "$image" | cut -c1-18)
            
            echo -e "${YELLOW}│ ${BLUE}%-18s${YELLOW} │ ${status_color}%-24s${YELLOW} │ ${PURPLE}%-18s${YELLOW} │ ${CYAN}%-18s${YELLOW} │${NC}" \
                "$name_short" "$status_short" "$ports_short" "$image_short"
        fi
    done
    
    # Footer because every good show needs a curtain call
    echo -e "${YELLOW}└────────────────────┴──────────────────────────┴────────────────────┴────────────────────┘${NC}"
    echo
    
    # Show total count because numbers make us feel productive
    count=$(docker ps -q | wc -l | tr -d ' ')
    if [ "$count" -eq "0" ]; then
        echo -e "${RED}No containers running. Have you considered actually running something?${NC}"
    elif [ "$count" -eq "1" ]; then
        echo -e "${GREEN}1 container running. It's a start!${NC}"
    else
        echo -e "${GREEN}$count containers running. Look at you, Docker superstar!${NC}"
    fi
}

# Run it if called directly, because that's what scripts do
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    pretty_docker_ps
fi
