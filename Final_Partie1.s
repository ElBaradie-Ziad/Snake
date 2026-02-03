.data
  return: .asciz "\n"  #(nouvelle ligne)  


.text
#Les deux instructions initialisent les registres a0 et t2 avec la valeur immédiate 10.
	li a0 10
	mv t2, a0
	#initialiser les registres t0 et t1 avec les valeurs immédiates 0 et 500 respectivement
	li t0, 0
	li t1, 500	# Charge immédiatement la valeur 500 dans le registre t1 (temporisation de 500 ms).

one: 	
	bge t0, t2, end	 # aller a la partie "end" du programme si t0 > = t2
	#Ces instructions incrémentent t0, copient sa valeur dans a0, puis utilisent l'appel système pour afficher la valeur de a0.
	addi t0, t0, 1
	mv a0, t0	# Copie la valeur de t0 dans a0 (pour l'affichage).
	li a7, 1	
	ecall
	
	#Ces instructions chargent l'adresse de la chaîne de caractères "return" dans a0 et utilisent l'appel système pour afficher la nouvelle ligne.
	la a0, return
	li a7, 4
	ecall
	
	mv a0, t1
	li a7, 32  
	ecall		# Appel système pour une temporisation de 500 ms.
	j one   # Saut conditionnel vers 'one' pour iterer la boucle

	
end:
	li a7, 10   
	ecall		#sortie du programme
	
