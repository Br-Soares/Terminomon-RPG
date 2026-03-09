# 👾 Terminomon RPG 🐢🔥💧

O **Terminomon RPG** transforma o teu terminal Linux num sistema de progressão Pokémon. Cada comando que digitas no terminal dá-te XP, permitindo-te subir de nível e completar a tua Pokédex enquanto trabalhas ou estudas.

---

> [!TIP]
> **[SUGESTÃO DE VÍDEO/GIF AQUI]:** Um mini-vídeo (GIF) de 5 segundos a abrir o terminal, o Pokémon a aparecer com o dashboard lateral e tu a digitares um comando onde o XP sobe no prompt.

---

## ✨ Funcionalidades

- **Progressão RPG:** Ganha +5 XP por cada comando executado e +20 XP por cada `git commit`.
- **Dashboard Visual:** Ao iniciar o terminal, visualiza um Pokémon aleatório e as tuas estatísticas de Dev (Comandos, Commits, Erros).
- **Prompt Dinâmico:** O teu nível e XP aparecem diretamente no prompt do terminal (integrado com P10K).
- **Álbum Pokédex:** Regista todos os Pokémon que encontras no teu terminal.

## 🚀 Instalação

### Pré-requisitos
Antes de instalares, garante que tens:
1. **Zsh** e **Oh My Zsh** instalados.
2. **pokemon-colorscripts** (disponível no AUR ou GitHub).
3. O tema **Powerlevel10k** (opcional, mas recomendado).

### Passo Único
Clona o repositório e executa o instalador:

```bash
# Clona o repositório via SSH
git clone git@github.com:O_TEU_USER/terminomon-rpg.git

# Acede à pasta do projeto
cd terminomon-rpg

# Atribui permissão de execução ao instalador e executa
chmod +x install.sh
./install.sh

[!IMPORTANT]
[SUGESTÃO DE PRINT AQUI]: Uma captura de ecrã do instalador a correr com as mensagens coloridas de sucesso.


🎮 Comandos do Jogo
Comando,Descrição
ver_pokedex,Abre o teu álbum de Pokémon capturados.
ver_pokedex <página>,Navega pelas páginas da Pokédex (ex: ver_pokedex 2).
pkstat,Recarrega as configurações do jogo e do terminal.

🛠️ Estrutura de Engenharia (Modularidade)
O projeto foi desenhado seguindo princípios de modularidade para separar a lógica do utilizador dos dados persistentes:

~/terminomon-rpg/: Contém o código fonte, o motor visual (rpg.sh) e o addon de integração.

~/.terminal_rpg/: Pasta de dados persistentes do utilizador (Stats, Pokédex, Shinies). Nota: Esta pasta é privada e não é sincronizada com o Git.

🤝 Contribuição
Este é um projeto da nossa mini-startup de jogos. Sente-te à vontade para abrir Issues ou enviar Pull Requests para:

Adicionar novos sistemas de batalha.

Evolução de Pokémon baseada em nível.

Novos bónus de XP para outras ferramentas de dev.

Desenvolvido por Bruno e Equipa.