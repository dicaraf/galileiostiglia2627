
/* VERIFICA - La sala del cinema
 * Una fila di 20 posti: ogni posto e' libero ('L') oppure occupato ('X').
 * Completa il corpo delle 4 funzioni segnate DA COMPLETARE, senza modificare
 * il resto. Il file compila gia': prova il programma mentre lo completi.
 * Gli indici vanno da 0 a NUM_POSTI - 1; all'utente i posti sono numerati da 1.
 */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NUM_POSTI    20
#define GIA_OCCUPATI 8
#define LIBERO       'L'
#define OCCUPATO     'X'

/* Funzioni gia' fatte */
int  leggiNumero(int min, int max);  /* legge un numero tra min e max      */
void preparaSala(char sala[]);       /* occupa a caso GIA_OCCUPATI posti   */
void stampaSala(char sala[]);        /* stampa numeri e stato dei posti    */

/* Funzioni da completare */
int  annullaPosto(char sala[], int posto);
void primoUltimoLibero(char sala[], int *primo, int *ultimo);
int  cercaUltimoGruppo(char sala[], int n);
int  prenotaInFondo(char sala[], int n, int *primo);

int main(void)
{
    char sala[NUM_POSTI];
    int scelta, posto, n, primo, primoL = -1, ultimoL = -1;

    srand(time(NULL));
    preparaSala(sala);
    do {
        stampaSala(sala);
        printf("1) Annulla  2) Prenota in fondo  3) Primo e ultimo libero  0) Esci: ");
        scelta = leggiNumero(0, 3);
        if (scelta == 1) {
            printf("Quale posto (1-%d)? ", NUM_POSTI);
            posto = leggiNumero(1, NUM_POSTI);
            if (annullaPosto(sala, posto - 1))
                printf(">> Prenotazione del posto %d annullata.\n", posto);
            else
                printf(">> Il posto %d era gia' libero.\n", posto);
        } else if (scelta == 2) {
            printf("Quanti posti vicini (1-%d)? ", NUM_POSTI);
            n = leggiNumero(1, NUM_POSTI);
            if (prenotaInFondo(sala, n, &primo))
                printf(">> Prenotati i posti dal %d al %d!\n", primo + 1, primo + n);
            else
                printf(">> Non ci sono %d posti liberi vicini.\n", n);
        } else if (scelta == 3) {
            primoUltimoLibero(sala, &primoL, &ultimoL);
            if (primoL == -1)
                printf(">> La sala e' tutta occupata.\n");
            else
                printf(">> Primo: %d   Ultimo: %d\n", primoL + 1, ultimoL + 1);
        }
    } while (scelta != 0);
    return 0;
}

/* ------------------------ Funzioni gia' fatte ------------------------ */

int leggiNumero(int min, int max)
{
    int numero = min - 1;

    scanf("%d", &numero);
    getchar();
    while (numero < min || numero > max) {
        printf("Valore non valido (%d-%d): ", min, max);
        scanf("%d", &numero);
        getchar();
    }
    return numero;
}

void preparaSala(char sala[])
{
    int posto;

    for (int i = 0; i < NUM_POSTI; i++)
        sala[i] = LIBERO;
    for (int i = 0; i < GIA_OCCUPATI; i++) {
        do {
            posto = rand() % NUM_POSTI;
        } while (sala[posto] == OCCUPATO);
        sala[posto] = OCCUPATO;
    }
}

void stampaSala(char sala[])
{
    for (int i = 0; i < NUM_POSTI; i++)
        printf("%3d", i + 1);
    printf("\n");
    for (int i = 0; i < NUM_POSTI; i++)
        printf("%3c", sala[i]);
    printf("\n");
}

/* ----------------------- Funzioni da completare ---------------------- */

/* Annulla la prenotazione del posto di indice "posto".
   Restituisce 1 se il posto era occupato, 0 se era gia' libero. */
int annullaPosto(char sala[], int posto)
{
    if (sala[posto] == LIBERO)
        return 0;
    sala[posto] = LIBERO;
    return 1;
}

/* Mette in *primo e *ultimo gli indici del primo e dell'ultimo posto
   libero. Se non ci sono posti liberi, entrambi devono valere -1. */
void primoUltimoLibero(char sala[], int *primo, int *ultimo)
{
    *primo = -1;
    *ultimo = -1;
    for (int i = 0; i < NUM_POSTI; i++) {
        if (sala[i] == LIBERO) {
            if (*primo == -1)
                *primo = i;
            *ultimo = i;
        }
    }
}

/* Cerca partendo dal FONDO (dall'ultimo posto verso il primo) un gruppo di "n"
   posti liberi vicini. Restituisce l'indice del suo posto piu' a sinistra, o -1. */
int cercaUltimoGruppo(char sala[], int n)
{
    int contatore = 0;

    for (int i = NUM_POSTI - 1; i >= 0; i--) {
        if (sala[i] == LIBERO) {
            contatore++;
            if (contatore == n)
                return i;
        } else {
            contatore = 0;
        }
    }
    return -1;
}

/* Prenota "n" posti vicini trovati con cercaUltimoGruppo. Se ci riesce mette
   in *primo l'indice del posto piu' a sinistra e restituisce 1, altrimenti 0. */
int prenotaInFondo(char sala[], int n, int *primo)
{
    *primo = cercaUltimoGruppo(sala, n);
    if (*primo == -1)
        return 0;
    for (int i = 0; i < n; i++)
        sala[*primo + i] = OCCUPATO;
    return 1;
}