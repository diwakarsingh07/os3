CC = gcc
CFLAGS = -O2 -Wall -Wextra -std=c11

all: star-telem

star-telem: star-telem.c
	$(CC) $(CFLAGS) -o star-telem star-telem.c

install: star-telem
	sudo install -m 755 star-telem /usr/local/bin/star-telem

clean:
	rm -f star-telem
