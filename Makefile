CC     = gcc
CFLAGS = -Wall -Wextra -g
B      = build

all: $(B)/verifier $(B)/lexer_seul

# Semaine 2 : analyseur complet Flex + Bison
$(B)/verifier: src/lexer.l src/parser.y
	mkdir -p $(B)
	bison -d -v -o $(B)/parser.tab.c src/parser.y
	flex -o $(B)/lex.yy.c src/lexer.l
	$(CC) $(CFLAGS) -DMODE_BISON -I$(B) $(B)/parser.tab.c $(B)/lex.yy.c -o $@

# Semaine 1 : lexer seul (affiche les tokens)
$(B)/lexer_seul: src/lexer.l
	mkdir -p $(B)
	flex -o $(B)/lex_seul.c src/lexer.l
	$(CC) $(CFLAGS) $(B)/lex_seul.c -o $@

test: $(B)/verifier
	@for f in tests/valides/*.algo; do \
	  printf "%-40s attendu VALIDE   -> " $$f; ./$(B)/verifier $$f 2>/dev/null | tail -1; done
	@for f in tests/invalides/*.algo; do \
	  printf "%-40s attendu INVALIDE -> " $$f; ./$(B)/verifier $$f 2>/dev/null | tail -1; done

clean:
	rm -rf $(B)

.PHONY: all test clean
