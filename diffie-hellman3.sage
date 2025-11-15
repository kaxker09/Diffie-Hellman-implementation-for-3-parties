from __future__ import print_function

def genField():
    #generowanie 
    b=10
    
    #zakres dla p
    x=2^(b-1)
    y=2^b-1
    
    #zakres dla n
    m=(x- 1)//2 + 1
    l=(y - 1)//2
    
    #inicjalizacja g i p 
    g=0
    p=0
    
    #szukanie liczby pierwszej p
    while True:
        n=next_prime(m)
        p=2*n+1
        if(is_prime(p) == True and p>2):
            break
        else:
            m+=1
     
    #inicjalizacja ciala
    F=GF(p)
    
    #generowanie generatora f podgrupy cyklicznej rzedu g 
    for z in F:
        if z == 0:
            continue
        if z.multiplicative_order() == n:
            g = z
            print(g)
            break
   
    return p,n,g

#funkjca do generowania kluczy publicznych i prywatnych
def genKey(p,n,g):
    kpriv = randint(2,n-1)
    kpub = power_mod(g,kpriv,p) 
    return kpriv, kpub


#generowanie x-sekret, oraz obliczanie K na potrzeby pierwszej wymiany kluczami
def krok1(g,n,p):
    x= randint(2,n-1)
    K = power_mod(g,x,p)
    return x, K

#obliczanie K2 na potrzeby drugiej rundy wymiany klucza
def krok2(K,x,p):
    K2 = power_mod(K,x,p)
    return K2

#obliczanie K3- wspólny sekret
def krok3(K,x,p):
    res = power_mod(K,x,p)
    return res
   
def main():
    p,n,g = genField() 
    
    kpriv_A, kpub_A = genKey(p,n,g)
    print("Klucze Alice")
    print("Prywatny: ", kpriv_A, "publiczny: ",kpub_A) 
    
    kpriv_B, kpub_B = genKey(p,n,g)
    print("Klucze Boba")
    print("Prywatny: ", kpriv_B ,"publiczny: ",kpub_B) 
    
    kpriv_C, kpub_C = genKey(p,n,g)
    print("Klucze Carol")
    print("Prywatny: ", kpriv_C, ",publiczny: ",kpub_C) 
    
    #krok1
    # x- losowo wygenerowa liczba, K g^x mod p
    x_a, K_a = krok1(g,n,p)
    x_b, K_b = krok1(g,n,p)
    x_c, K_c = krok1(g,n,p)
    
    #wyjscie - x Alice, Boba, Carol oraz obliczone przez nich K=g^x mod p
    print("x Alice- ",x_a,"K- ", K_a)
    print("x Boba- ",x_b,"K- ", K_b)
    print("x Carol- ",x_c,"K- ", K_c)
    
    #krok 2- obliczenie K2 oraz krok 3- obliczenie sekretu
    #wyjscie: K2, sekret
    #Bob oblicza K2, które następnie wysła Carol, następnie Carol oblicza sekret
    K_b2 = krok2(K_a,x_b,p)
    sec_C = krok3(K_b2,x_c,p)
    
    print("Sekret Carol", sec_C)
    
    #Carol oblicza K2, które następnie wysyła Alice, następnie Alice oblicza sekret
    K_c2 = krok2(K_b,x_c,p)
    sec_A = krok3(K_c2,x_a,p)
    
    print("Sekret Alice", sec_A)
    
    #Alica oblicza K2, które następnie wysyłą Alice, następnie Bob oblicza sekret
    K_a2 = krok2(K_c,x_a,p)
    sec_B = krok3(K_a2, x_b,p)
    
    print("Sekret Boba", sec_B)
    
    #sprawdzenie czy sekret wyliczony przez kazdego z uczestnikow jest taki sam
    if sec_A == sec_B and sec_C == sec_B:
        print('success')
    else:
        print(-1)
    
if __name__=="__main__":
    main()
    
