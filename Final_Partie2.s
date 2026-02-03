.data 
la_chaine : .asciz "valeur contenant le registre t0\n\0" 
return: .asciz "\n"  
.eqv RCR, 0xffff0000   #associer un nom à une valeur constante 
.eqv RDR, 0xffff0004

.text 
	# On charge des données qu'on utilisera par la suite
	li t0, 1
	la t1, la_chaine
	la t2, return 
	
two: 
	mv a0, t1	
	li a7, 4
	ecall 			# Affiche une chaîne de caractère
	
	mv a0, t0
	li a7, 1
	ecall			# Affiche l'entier t0
	
	mv a0, t2
	li a7, 4
	ecall			# Affiche une chaîne de caractère
	
	li a0, 500
	li a7, 32  
	ecall			# Attend 500ms
	
	lw a1, RCR
	beqz a1, two  		# Vérifie si la valeur du registre a1 est égale à zéro. Si oui, on reboucle
	
	lw a2, RDR
	li a3, 'o'
	beq a2, a3, decrement	# vérifie si la valeur du registre a2 (qui contient le code ASCII de la touche pressée) est égale à la valeur ASCII du caractère 'o'. Si c'est le cas, le programme sautera à l'étiquette decrement.
	li a3, 'p'		# charge la valeur ASCII du caractère 'p' dans le registre a3.
	beq a2, a3, increment	# Si la touche pressée est p, on incrémente
	li a3, 'x'		# charge la valeur ASCII du caractère 'x' dans le registre a3.
	beq a2, a3, end		# Si la touche pressée est x, on arrête le programme
	j two
	
decrement:
	addi t0, t0, -1		# on décrémente t0
	j two
	
increment:
	addi t0, t0, 1		# on incrémente t0
	j two
end:
	li a7, 10   
	ecall			#l'appel système de sortie du programme
		
