# ==========================================================
# TERMINOMON RPG - ADDON MODULE
# ==========================================================
# Este módulo contém toda a lógica Pokémon e RPG.

# --- 1. CONFIGURAÇÕES DE CAMINHOS ---
RPG_PROJECT_DIR="$HOME/terminomon-rpg"
DATA_DIR="$HOME/.terminal_rpg"
DB_PATH="$DATA_DIR/stats.db"

# --- 2. INICIALIZAÇÃO VISUAL ---
if [[ -f "$RPG_PROJECT_DIR/rpg.sh" ]]; then
    clear
    source "$RPG_PROJECT_DIR/rpg.sh"
fi

# --- 3. FUNÇÃO DE STATUS DO PROMPT ---
rpg_status() {
    if [[ -f "$DB_PATH" ]]; then
        local xp=$(grep "XP=" "$DB_PATH" | cut -d= -f2)
        local lvl=$(grep "LEVEL=" "$DB_PATH" | cut -d= -f2)
        echo -n "%F{yellow}LVL $lvl%f | %F{green}XP $xp%f"
    fi
}

# --- 4. LÓGICA DE XP E COMANDOS (HOOKS) ---
preexec() {
    last_cmd="$1"
}

precmd() {
    if [[ -f "$DB_PATH" ]]; then
        source <(sed 's/\\n/\n/g' "$DB_PATH" | sed 's/^/export /')
        local exit_status=$?

        # --- NOVA LÓGICA DE INTEGRAÇÃO ---
        local xp_buffer="$HOME/.rpg_xp_buffer"
        local extra_xp=0
        if [[ -f "$xp_buffer" ]]; then
            extra_xp=$(cat "$xp_buffer" | tr -d '[:space:]')
            [[ ! "$extra_xp" =~ ^[0-9]+$ ]] && extra_xp=0
            
            if [[ "$extra_xp" -gt 0 ]]; then
                echo -e "\e[1;35m[RPG] +$extra_xp XP das tuas Missões Reais! ✨\e[0m"
                echo "0" > "$xp_buffer" 
            fi
        fi
        # --------------------------------

        # Soma 5 (do comando) + o XP que veio do Flutter
        XP=$((XP + 5 + extra_xp))
        COMMANDS=$((COMMANDS + 1))
        [[ $exit_status -ne 0 ]] && ERRORS=$((ERRORS + 1))

        # Cálculo de Level Up
        local new_lvl=1
        local total_threshold=0
        while true; do
            total_threshold=$(( total_threshold + (new_lvl * 100) ))
            if [[ $XP -ge $total_threshold ]]; then
                new_lvl=$((new_lvl + 1))
            else
                break
            fi 
        done
        LEVEL=$new_lvl
        
        # Guarda no stats.db
        printf "XP=$XP\nLEVEL=$LEVEL\nCOMMANDS=$COMMANDS\nERRORS=$ERRORS\nCOMMITS=$COMMITS" > "$DB_PATH"
    fi
}

# --- 5. OVERRIDE DO GIT (XP POR COMMIT) ---
git() {
    if [[ "$1" == "commit" ]]; then
        command git "$@"
        local ret=$?
        if [ $ret -eq 0 ] && [[ -f "$DB_PATH" ]]; then
            source <(sed 's/\\n/\n/g' "$DB_PATH" | sed 's/^/export /')
            printf "XP=$((XP + 20))\nLEVEL=$LEVEL\nCOMMANDS=$COMMANDS\nERRORS=$ERRORS\nCOMMITS=$((COMMITS + 1))" > "$DB_PATH"
            echo -e "\e[1;32m[RPG] +20 XP por commit!\e[0m"
        fi
        return $ret
    else
        command git "$@"
    fi
}

# --- 6. FUNÇÃO POKÉDEX ---
ver_pokedex() {
    local ALL_NAMES="$DATA_DIR/all_names.txt"
    local CAUGHT="$DATA_DIR/pokedex.txt"
    local SHINIES="$DATA_DIR/shinies.txt"
    
    local page_size=20
    local page=${1:-1}
    local start_line=$(( (page - 1) * page_size + 1 ))
    local end_line=$(( start_line + page_size - 1 ))
    local total_all=$(wc -l < "$ALL_NAMES")
    
    [[ $end_line -gt $total_all ]] && end_line=$total_all

    echo -e "\n\e[1;36m      -= ÁLBUM POKÉDEX: PÁGINA $page =-\e[0m"
    
    sed -n "${start_line},${end_line}p" "$ALL_NAMES" | nl -v $start_line | while read id name; do
        if grep -q "^$name$" "$CAUGHT"; then
            local s_icon=""
            grep -q "^$name$" "$SHINIES" && s_icon="✨"
            echo -ne "\e[1;34m#$(printf "%03d" $id)\e[0m \e[1m${name}\e[0m $s_icon\n"
            pokemon-colorscripts -n $name $(grep -q "^$name$" "$SHINIES" && echo "-s") --no-title
        else
            echo -e "\e[1;30m#$(printf "%03d" $id) ???\e[0m"
        fi
        echo -e "\e[1;37m------------------------------------------\e[0m"
    done
    echo -e "\n\e[1;30mPróxima página: ver_pokedex $((page + 1))\e[0m"
}

# --- 7. FUNÇÃO SHINY DEX (COLEÇÃO ESPECIAL) ---
ver_shinies() {
    local SHINIES="$DATA_DIR/shinies.txt"
    local ALL_NAMES="$DATA_DIR/all_names.txt"
    
    if [[ ! -s "$SHINIES" ]]; then
        echo -e "\n\e[1;31m[!] Ainda não encontraste nenhum Pokémon Shiny. Continua a trabalhar!\e[0m"
        return
    fi

    local page_size=20
    local page=${1:-1}
    local start_line=$(( (page - 1) * page_size + 1 ))
    local end_line=$(( start_line + page_size - 1 ))
    local total_shinies=$(wc -l < "$SHINIES")
    
    [[ $end_line -gt $total_shinies ]] && end_line=$total_shinies

    echo -e "\n\e[1;33m      ✨ COLEÇÃO DE ELITE: SHINIES (PÁG $page) ✨\e[0m"
    echo -e "\e[1;30m      (Total capturados: $total_shinies)\e[0m"
    
    sed -n "${start_line},${end_line}p" "$SHINIES" | while read name; do
        local id=$(grep -n "^$name$" "$ALL_NAMES" | cut -d: -f1)
        echo -ne "\e[1;34m#$(printf "%03d" $id)\e[0m \e[1;33m${name} ✨\e[0m\n"
        pokemon-colorscripts -n "$name" -s --no-title
        
        echo -e "\e[1;37m------------------------------------------\e[0m"
    done

    if [[ $end_line -lt $total_shinies ]]; then
        echo -e "\n\e[1;30mPróxima página: ver_shinies $((page + 1))\e[0m"
    else
        echo -e "\n\e[1;32m[ FIM DA LISTA DE ELITE ]\e[0m"
    fi
}