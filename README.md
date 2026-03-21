# 👾 Terminomon RPG 🐢🔥💧

O **Terminomon RPG** transforma o teu terminal Linux num sistema de progressão contínua. Cada comando que digitas, cada commit que fazes e cada missão(tasks,de uma integração a parte, falada mais a frente) que completas no teu gestor de tarefas converte-se em XP. Sobe de nível, conquista Ranks de Engenharia e completa a tua Pokédex enquanto trabalhas.

---

> [!TIP]
> **[SUGESTÃO DE VÍDEO/GIF AQUI]:** *Adiciona um mini-vídeo (GIF) de 5 segundos a abrir o terminal, o Pokémon a aparecer com o dashboard lateral (mostrando o ciclo Dia/Noite) e a execução de um comando onde o XP sobe no prompt.*

---

## ✨ Funcionalidades Principais

### 🎮 Progressão Baseada no Terminal
- **Grind Diário:** Ganha `+5 XP` por cada comando válido executado.
- **Git Rewards:** O teu esforço no código é recompensado com `+20 XP` por cada `git commit`.
- **Encontros Aleatórios:** Sempre que abres um novo terminal, um Pokémon selvagem aparece.
- **Caça aos Shinies (✨):** Tens 3% de chance de encontrar um Pokémon Shiny raro, que te garante um bónus massivo de `+50 XP` na primeira captura!

### 📊 Dashboard Visual Avançado
- **Estatísticas em Tempo Real:** Mostra os teus comandos totais e commits.
- **Ciclo Dia/Noite:** O painel adapta as cores e ícones (☀️/🌙) com base na hora do teu sistema operativo.
- **Barra de Progresso (XP):** Uma barra visual interativa mostra o teu progresso exato até ao próximo nível.

### 🏆 Sistema de Ranks de Engenharia
À medida que o teu Level sobe, o teu título no terminal evolui:
* **Lvl 1 - 19:** `Terminal Apprentice` ⚪
* **Lvl 20 - 49:** `Command Operator` 🟢
* **Lvl 50 - 69:** `Script Architect` 🔵
* **Lvl 70 - 99:** `System Guardian` 🟣
* **Lvl 100+:** `Kernel Sage` 🟡

### 🔗 Ecossistema Integrado (Sticky-RPG)
O Terminomon não vive isolado. Ele lê o ficheiro `.rpg_xp_buffer` para receber XP(+10 XP por task) de aplicações externas! Com o comando `nota`, podes abrir a aplicação Flutter **Sticky-RPG**, completar missões reais (estudar, codar, etc.) e receber o XP diretamente no teu terminal. Para mais informações acessar link do github `https://github.com/Br-Soares/Sticky-RPG`

`Importantes`: Tanto o Terminomon-RPG quanto o Sticky-RPG podem ser utlizados separamente.

---

## 🚀 Instalação e Configuração

### Pré-requisitos
1. **Zsh** e **Oh My Zsh** instalados. Github: `https://github.com/ohmyzsh/ohmyzsh`
2. O pacote **pokemon-colorscripts**, baixar no gitlab:`https://gitlab.com/phoneybadger/pokemon-colorscripts` (necessário para os gráficos e pokemons no terminal).
3. Tema **Powerlevel10k** (para o prompt personalizado). Github: `https://github.com/romkatv/powerlevel10k`

### Passo 1: Clonar e Instalar
```bash
# Clona o repositório
git clone git@github.com:O_TEU_USER/terminomon-rpg.git

# Acede à pasta do projeto
cd terminomon-rpg

# Atribui permissão de execução ao instalador e executa
chmod +x install.sh
./install.sh