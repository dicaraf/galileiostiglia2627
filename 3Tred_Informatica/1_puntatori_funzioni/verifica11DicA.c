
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
int  prenotaPosto(char sala[], int posto);
void contaPosti(char sala[], int *liberi, int *occupati);
int  cercaConsecutivi(char sala[], int n);
int  prenotaGruppo(char sala[], int n, int *primo);

int main(void)
{
    char sala[NUM_POSTI];
    int scelta, posto, n, primo, liberi = 0, occupati = 0;

    srand(time(NULL));
    preparaSala(sala);
    do {
        stampaSala(sala);
        printf("1) Prenota  2) Prenota posti vicini  3) Conta  0) Esci: ");
        scelta = leggiNumero(0, 3);
        if (scelta == 1) {
            printf("Quale posto (1-%d)? ", NUM_POSTI);
            posto = leggiNumero(1, NUM_POSTI);
            if (prenotaPosto(sala, posto - 1))
                printf(">> Posto %d prenotato!\n", posto);
            else
                printf(">> Il posto %d e' gia' occupato.\n", posto);
        } else if (scelta == 2) {
            printf("Quanti posti vicini (1-%d)? ", NUM_POSTI);
            n = leggiNumero(1, NUM_POSTI);
            if (prenotaGruppo(sala, n, &primo))
                printf(">> Prenotati i posti dal %d al %d!\n", primo + 1, primo + n);
            else
                printf(">> Non ci sono %d posti liberi vicini.\n", n);
        } else if (scelta == 3) {
            contaPosti(sala, &liberi, &occupati);
            printf(">> Liberi: %d   Occupati: %d\n", liberi, occupati);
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

/* ----------------------- Funzioni da completare SOLUZIONI ---------------------- */

/* Prenota il posto di indice "posto".
   Restituisce 1 se ci riesce, 0 se il posto era gia' occupato. */
int prenotaPosto(char sala[], int posto)
{
    if (sala[posto] == OCCUPATO)
        return 0;
    sala[posto] = OCCUPATO;
    return 1;
}

/* Conta i posti liberi e quelli occupati e li restituisce
   tramite i puntatori "liberi" e "occupati". */
void contaPosti(char sala[], int *liberi, int *occupati)
{
    *liberi = 0;
    *occupati = 0;
    for (int i = 0; i < NUM_POSTI; i++) {
        if (sala[i] == LIBERO)
            (*liberi)++;
        else
            (*occupati)++;
    }
}

/* Cerca il primo gruppo di "n" posti liberi uno accanto all'altro.
   Restituisce l'indice del primo posto del gruppo, oppure -1. */
int cercaConsecutivi(char sala[], int n)
{
    int contatore = 0;

    for (int i = 0; i < NUM_POSTI; i++) {
        if (sala[i] == LIBERO) {
            contatore++;
            if (contatore == n)
                return i - n + 1;
        } else {
            contatore = 0;
        }
    }
    return -1;
}

/* Prenota "n" posti vicini usando cercaConsecutivi e prenotaPosto.
   Se ci riesce mette in *primo l'indice del primo posto prenotato e
   restituisce 1, altrimenti restituisce 0. */
int prenotaGruppo(char sala[], int n, int *primo)
{
    *primo = cercaConsecutivi(sala, n);
    if (*primo == -1)
        return 0;
    for (int i = 0; i < n; i++)
        prenotaPosto(sala, *primo + i);
    return 1;
}