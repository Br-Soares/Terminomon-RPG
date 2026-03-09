#!/bin/bash

# Cores para o terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # Sem cor

echo -e "${BLUE}=== Terminomon RPG: Instalador ===${NC}\n"

# 1. Verificar dependências
echo -e "${YELLOW}[1/4] Verificando dependências...${NC}"
if ! command -v pokemon-colorscripts >/dev/null; then
    echo "Erro: pokemon-colorscripts não encontrado. Por favor, instala-o primeiro."
    exit 1
else
    echo -e "${GREEN}OK: pokemon-colorscripts encontrado!${NC}"
fi

# 2. Criar estrutura de dados
echo -e "${YELLOW}[2/4] Configurando pastas de dados...${NC}"
mkdir -p "$HOME/.terminal_rpg"
echo -e "${GREEN}OK: Pasta ~/.terminal_rpg pronta.${NC}"

# 3. Dar permissões aos scripts
echo -e "${YELLOW}[3/4] Ajustando permissões...${NC}"
chmod +x rpg.sh
chmod +x terminomon.addon.zsh
echo -e "${GREEN}OK: Permissões atualizadas.${NC}"

# 4. Configurar o .zshrc
echo -e "${YELLOW}[4/4] Integração com o Zsh...${NC}"
ZSHRC="$HOME/.zshrc"
ADDON_LINE="source $HOME/terminomon-rpg/terminomon.addon.zsh"

if grep -q "terminomon.addon.zsh" "$ZSHRC"; then
    echo -e "${GREEN}O link já existe no teu .zshrc!${NC}"
else
    echo -e "\n# Link para o Terminomon RPG\n$ADDON_LINE" >> "$ZSHRC"
    echo -e "${GREEN}Sucesso: Link adicionado ao fim do teu .zshrc.${NC}"
fi

echo -e "\n${BLUE}Instalação concluída! Reinicia o terminal ou digita 'source ~/.zshrc'${NC}"
