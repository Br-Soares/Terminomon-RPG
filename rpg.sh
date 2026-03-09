#!/bin/zsh

# --- 1. Configurações de Caminhos e Auto-Inicialização ---
DATA_DIR="$HOME/.terminal_rpg"
DB_PATH="$DATA_DIR/stats.db"
POKEDEX_FILE="$DATA_DIR/pokedex.txt"
SHINY_FILE="$DATA_DIR/shinies.txt"
ALL_POKES_FILE="$DATA_DIR/all_names.txt"

# Cria a pasta de dados se não existir
mkdir -p "$DATA_DIR"

# Garante que os ficheiros de texto existem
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
    # Usamos printf para garantir que as quebras de linha ficam corretas no ficheiro
    printf "XP=0\nLEVEL=1\nCOMMANDS=0\nERRORS=0\nCOMMITS=0" > "$DB_PATH"
fi

# --- 2. Sistema de Identificação e Sorteio ---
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

# --- 4. Carregar Dados e Atualizar XP ---
# Extrair valores usando 'export' temporário para facilitar
source <(sed 's/\\n/\n/g' "$DB_PATH" | sed 's/^/export /')

# Soma o bónus do encontro atual (Shiny)
XP=$((XP + BONUS_EVENTO))

# Salva de volta (garantindo o formato correto)
printf "XP=$XP\nLEVEL=$LEVEL\nCOMMANDS=$COMMANDS\nERRORS=$ERRORS\nCOMMITS=$COMMITS" > "$DB_PATH"

TOTAL_VISTOS=$(sort -u "$POKEDEX_FILE" | wc -l)
TOTAL_SHINIES=$(sort -u "$SHINY_FILE" | wc -l)

# --- 5. Renderizar Pokémon ---
clear # Limpa para o Pokémon aparecer no topo
poke_out=$(eval $POKE_CMD)
echo "$poke_out"
poke_height=$(echo "$poke_out" | wc -l)

# --- 6. Lógica da Barra de Progresso ---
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

# --- 7. Escrita Lateral (Status Dashboard) ---
col=50
# Move o cursor para cima para alinhar com o Pokémon
tput cuu $((poke_height))

write_r() { 
    tput cuf $col
    echo -e "$1"
}

write_r "\e[1;36m─── POKÉDEX ───\e[0m"
write_r "Nome:   \e[1m#$(printf "%03d" $POKE_ID) ${POKE_NAME}\e[0m"
write_r "Status: $STATUS_POKE"
write_r "Vistos: \e[1;35m$TOTAL_VISTOS\e[0m / $TOTAL_EXISTENTES"
write_r "Shinies: \e[1;33m$TOTAL_SHINIES\e[0m ✨"
write_r ""
write_r "\e[1;33m─── PROGRESSO ───\e[0m"
write_r "XP: [${bar}] ${percent}%"
write_r "🧙 Dev Level: $LEVEL"
write_r "⭐ Total XP: $XP / $xp_proximo"
write_r ""
write_r "\e[1;34m─── STATUS RPG ───\e[0m"
write_r "⚔ Cmds: $COMMANDS"
write_r "🧠 Commits: $COMMITS"  

# Reposiciona o cursor abaixo do Pokémon para o prompt do terminal
tput cup $((poke_height + 5)) 0
