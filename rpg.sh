#!/bin/zsh

# ==========================================================
# TERMINOMON RPG - MOTOR VISUAL E LÓGICA DE RENDERIZAÇÃO
# ==========================================================

# --- 1. CONFIGURAÇÕES DE CAMINHOS E INICIALIZAÇÃO DO AMBIENTE ---
DATA_DIR="$HOME/.terminal_rpg"
DB_PATH="$DATA_DIR/stats.db"
POKEDEX_FILE="$DATA_DIR/pokedex.txt"
SHINY_FILE="$DATA_DIR/shinies.txt"
ALL_POKES_FILE="$DATA_DIR/all_names.txt"

mkdir -p "$DATA_DIR"
touch "$POKEDEX_FILE" "$SHINY_FILE"

# Se o ficheiro de nomes não existe, gera-o (requer pokemon-colorscripts)
if [[ ! -f "$ALL_POKES_FILE" ]]; then
    if command -v pokemon-colorscripts >/dev/null; then
        pokemon-colorscripts -l > "$ALL_POKES_FILE"
    else
        echo "Erro: Instala o pokemon-colorscripts primeiro!"
        exit 1
    fi
fi

# Inicializa a Base de Dados se for a primeira vez
if [[ ! -f "$DB_PATH" ]]; then
    printf "XP=0\nLEVEL=1\nCOMMANDS=0\nERRORS=0\nCOMMITS=0" > "$DB_PATH"
fi

# --- 2. ALGORITMO DE SELEÇÃO ALEATÓRIA ---
TOTAL_EXISTENTES=$(wc -l < "$ALL_POKES_FILE")
RANDOM_LINE=$(( (RANDOM % TOTAL_EXISTENTES) + 1 ))
POKE_NAME=$(sed "${RANDOM_LINE}q;d" "$ALL_POKES_FILE" | xargs)
POKE_ID=$RANDOM_LINE

# --- 3. Lógica de SHINY e Captura ---
IS_SHINY=false
BONUS_EVENTO=0 

if [[ $(( RANDOM % 100 )) -lt 3 ]]; then 
    IS_SHINY=true
    POKE_CMD="pokemon-colorscripts -n $POKE_NAME -s --no-title"
    STATUS_POKE="\e[1;33m✨ SHINY ENCOUNTER! ✨\e[0m"
    if ! grep -q "^$POKE_NAME$" "$SHINY_FILE"; then
        echo "$POKE_NAME" >> "$SHINY_FILE"
        BONUS_EVENTO=50 
    fi
else
    POKE_CMD="pokemon-colorscripts -n $POKE_NAME --no-title"
    if grep -q "^$POKE_NAME$" "$POKEDEX_FILE"; then
        STATUS_POKE="\e[1;32m[CAPTURED]\e[0m"
    else
        STATUS_POKE="\e[5;1;35m[NEW ENCOUNTER!]\e[0m"
        echo "$POKE_NAME" >> "$POKEDEX_FILE"
    fi
fi

# --- 4. CARREGAR DADOS E ATUALIZAR XP ---
source <(sed 's/\\n/\n/g' "$DB_PATH" | sed 's/^/export /')

XP=$((XP + BONUS_EVENTO))

printf "XP=$XP\nLEVEL=$LEVEL\nCOMMANDS=$COMMANDS\nERRORS=$ERRORS\nCOMMITS=$COMMITS" > "$DB_PATH"

TOTAL_VISTOS=$(sort -u "$POKEDEX_FILE" | wc -l)
TOTAL_SHINIES=$(sort -u "$SHINY_FILE" | wc -l)

# --- 5. RENDERIZAR POKEMON ---
clear 
poke_out=$(eval $POKE_CMD)
echo "$poke_out"
poke_height=$(echo "$poke_out" | wc -l)

# --- 6. CÁLCULO DE PROGRESSÃO (NÍVEL E XP) ---
xp_proximo=$(( (LEVEL * (LEVEL + 1) / 2) * 100 ))
xp_anterior=$(( ((LEVEL - 1) * LEVEL / 2) * 100 ))

if [[ $XP -ge $xp_proximo ]]; then
    LEVEL=$((LEVEL + 1))
    printf "XP=$XP\nLEVEL=$LEVEL\nCOMMANDS=$COMMANDS\nERRORS=$ERRORS\nCOMMITS=$COMMITS" > "$DB_PATH"
fi

percent=$(( (XP - xp_anterior) * 100 / (xp_proximo - xp_anterior) ))
[[ $percent -gt 100 ]] && percent=100

bar_size=10
filled=$(( (percent * bar_size) / 100 ))
bar=""
for i in {1..$filled}; do bar="${bar}█"; done
for i in {1..$((bar_size - filled))}; do bar="${bar}░"; done

# --- LÓGICA DE CICLO DE RELÓGIO ---
HORA_NUM=$(date +%H)
HORA_SISTEMA=$(date +"%H:%M")

if [[ $HORA_NUM -ge 20 || $HORA_NUM -lt 06 ]]; then
    IS_NIGHT=true
    ICONE_PRINCIPAL="🌙" 
    COR_HORA="\e[1;34m"   
else
    IS_NIGHT=true 
    ICONE_PRINCIPAL="☀️"  
    COR_HORA="\e[1;33m"   
fi

# --- 7. INTERFACE GRÁFICA LATERAL (DASHBOARD) ---
col_centro=48   
col_status=60

tput cuu $((poke_height - 1)) 

write_at() {
    local c=$1
    local txt=$2
    tput cuf $c
    echo -e "$txt"
}

write_at $col_centro "${ICONE_PRINCIPAL} ${COR_HORA}${HORA_SISTEMA}\e[0m"
tput cuu 1
write_at $col_status "\e[1;36m─── POKÉDEX ───\e[0m"

#LINHA DO STATUS (NIGHT/DAY)
if $IS_NIGHT; then
    write_at $col_centro "  \e[1;34mNight\e[0m"
else
    write_at $col_centro "  \e[1;33mDay\e[0m"
fi
tput cuu 1
write_at $col_status "Nome:   \e[1m#$(printf "%03d" $POKE_ID) ${POKE_NAME}\e[0m"

#INFOS DO STATUS GERAIS
write_at $col_status "Status: $STATUS_POKE"
write_at $col_status "Vistos: \e[1;35m$TOTAL_VISTOS\e[0m / $TOTAL_EXISTENTES"
write_at $col_status "Shinies: \e[1;33m$TOTAL_SHINIES\e[0m ✨"

write_at $col_centro "\e[1;30m│\e[0m"
tput cuu 1
write_at $col_status ""
write_at $col_status "\e[1;33m─── PROGRESSO ───\e[0m"

write_at $col_centro "\e[1;30m│\e[0m"
tput cuu 1
write_at $col_status "Rank:   \e[1;32m$eng_rank\e[0m"
write_at $col_status "XP: [${bar}] ${percent}%"

write_at $col_status "🧙 Dev Level: $LEVEL"
write_at $col_status "⭐ Total XP: $XP / $xp_proximo"

write_at $col_status ""
write_at $col_status "\e[1;34m─── STATUS RPG ───\e[0m"
write_at $col_status "⚔ Cmds: $COMMANDS"
write_at $col_status "🧠 Commits: $COMMITS"

tput cup $((poke_height + 5)) 0