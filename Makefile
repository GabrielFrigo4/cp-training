.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Competitive Computing Hub
# ----------------------------------------------------------------

CXX        ?= c++
CXXFLAGS   ?= -std=c++23 -O2 -Wall -Wextra
STACK_FLAG ?= -Wl,-z,stack-size=268435456
PYTHON     ?= python3

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel hooks ci all help setup setup-hooks test test-tool test-algorithms format clang-format prettier lint stats clean check-binaries

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Competitive Computing — Maratona de Programação & Automação\n"; \
	_ui_help_sec "Ambiente & Toolchain:"; \
	_ui_help_cmd "setup"          "Configura hooks do Git, permissões e valida compilador"; \
	_ui_help_cmd "setup-hooks"    "Ativa o diretório .githooks no git local"; \
	_ui_help_sec "Testes & Validação:"; \
	_ui_help_cmd "test"           "Executa toda a suíte de testes (CLI + Algoritmos C++23)"; \
	_ui_help_cmd "test-tool"      "Executa testes unitários do CLI (tools/cp_tool.py)"; \
	_ui_help_cmd "test-algorithms" "Compila e valida todos os componentes de algorithms/"; \
	_ui_help_sec "Qualidade & Estatísticas:"; \
	_ui_help_cmd "format"         "Formata códigos C++ (clang-format) e documentação (prettier)"; \
	_ui_help_cmd "clang-format"   "Formata arquivos C/C++ com clang-format"; \
	_ui_help_cmd "prettier"       "Formata documentações Markdown com Prettier"; \
	_ui_help_cmd "lint"           "Verifica sintaxe Python e ausência de binários rastreados"; \
	_ui_help_cmd "stats"          "Exibe estatísticas consolidadas de problemas e categorias"; \
	_ui_help_sec "Limpeza:"; \
	_ui_help_cmd "clean"          "Remove executáveis, binários compilados e temporários"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### SETUP & ENVIRONMENT
### ================================
setup: setup-hooks
	echo "Verificando ferramentas do sistema..."
	command -v $(CXX) > "/dev/null" 2>&1 && echo "  [OK] Compilador C++: $$($(CXX) --version | head -n 1)" || echo "  [AVISO] Compilador $(CXX) não encontrado!"
	command -v $(PYTHON) > "/dev/null" 2>&1 && echo "  [OK] Interpretador Python: $$($(PYTHON) --version)" || echo "  [AVISO] Python 3 não encontrado!"
	chmod 0755 tools/cpt tools/cptool 2> "/dev/null" || true
	echo "Setup do repositório concluído com sucesso!"

setup-hooks:
	echo "Configurando hooks do Git..."
	chmod 0755 .githooks/*
	git config core.hooksPath .githooks
	echo "core.hooksPath configurado para .githooks"

### ================================
### TESTING & VERIFICATION
### ================================
test: test-tool test-algorithms
	echo "Todos os testes foram concluídos com êxito!"

test-tool:
	echo "Executando testes unitários do CLI..."
	$(PYTHON) tests/test_cp_tool.py

test-algorithms:
	echo "Compilando e testando biblioteca de algoritmos (C++23)..."
	$(CXX) $(CXXFLAGS) tests/test_algorithms.cpp -o tests/test_algos_bin
	./tests/test_algos_bin
	rm -f tests/test_algos_bin

format: clang-format prettier
	$(UI) ok "Formatação concluída!"
clang-format:
	echo "🎨 Formatando códigos C/C++ com clang-format..."
	find . -type f \( -name "*.cpp" -o -name "*.hpp" -o -name "*.c" -o -name "*.h" \) -not -path "*/.*" -exec clang-format -i {} + 2> "/dev/null" || true

prettier:
	echo "🎨 Formatando documentações e configurações com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	fi

lint: check-binaries
	echo "Verificando sintaxe de scripts Python..."
	$(PYTHON) -m py_compile tools/cp_tool.py tests/test_cp_tool.py
	echo "Sintaxe Python validada!"

check-binaries:
	echo "Verificando se há binários compilados rastreados pelo Git..."
	TRACKED_BINS=$$(git ls-files | grep -E '\.(exe|out|app|bin|o|obj|a|so|dylib)$$' || true); \
	if [ -n "$$TRACKED_BINS" ]; then \
		echo "ERRO: Binários rastreados encontrados: $$TRACKED_BINS" >&2; \
		exit 1; \
	fi
	echo "Nenhum binário indevido rastreado no repositório."

stats:
	$(PYTHON) tools/cp_tool.py stats

### ================================
### CLEANUP
### ================================
clean:
	$(UI) step "Removendo arquivos temporários, caches, .venv e binários compilados..."
	rm -rf .venv
	rm -f tests/test_algos_bin
	find . -type f \( -name "main_bin" -o -name "*.exe" -o -name "*.out" -o -name "a.out" -o -name "output.txt" -o -name "actual.txt" -o -name "diff.txt" \) -exec rm -f {} +
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Limpeza concluída."

hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "core.hooksPath -> .githooks"

ci: test
	$(UI) ok "Pipeline local CI concluído"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
