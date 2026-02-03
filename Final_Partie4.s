.data
return: .asciz "\n"  
space: .asciz " "  

taille: .word 8	# d�finie arbitrairement

.text

	j main

F_creer:		#en consid�rant que l'espace � allouer est le nombre de cases atteignables par le serpent (sans compter les obstacles internes) + la tete et la queue de la file
	# prologue 
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	
	lw a0 taille			
	li a7 9		# allocation du tableau
	ecall
	
	li t0 110		# initialisation de la premi�re case occup�e par le serpent (case (1,1)) � 0
	li t1 2		# initialisation des deux premi�res cases (t�te et queue) � l'indice de la premi�re case du serpent (2)
	sw t1 0(a0)
	sw t1 4(a0)
	sw t0 8(a0)
	
	# �pilogue
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)
	addi sp sp 12
	jr ra

F_enfiler:
# entr�es : a0 le tableau et a1 le nouveau pixel
	# prologue
	addi sp sp -20
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	
	# corps
	
	mv t1 a0		# t1 = tableau a0 temporaire
	
	# si l'indice de la queue est le dernier indice du tableau:
	lw t0 4(a0)		# t0 = indice de la queue
	lw t2 taille
	addi t2 t2 -1
	beq t0 t2 retour_debut_file
	
	# sinon:	
	addi t0 t0 1		# t0 = indice de la queue + 1
	sw t0 4(a0)		# indice de la nouvelle queue = indice de la pr�cedente + 1
	
	loop_indice_queue:	# parcours de t1 juqu'� l'indice de la case dans laquelle �crire
		addi t1 t1 4		
		addi t0 t0 -1
		bnez t0 loop_indice_queue
	sw a1 0(t1)		# �criture de a1 dans la nouvelle queue du tableau
	j end_enfiler
	

	retour_debut_file:
		# si le tableau �tait d�j� enti�rement rempli:
		li t2 2
		lw t3 0(a0)
		beq t2 t3 tableau_deja_rempli
		
		# si ce n'est pas le cas:
		sw t2 4(a0)	# nouvelle queue en indice 2
		sw a1 8(a0)	# �criture de a1 dans la nouvelle queue du tableau
		
		j end_enfiler
	
			
	tableau_deja_rempli:
		j end_enfiler
	
	end_enfiler:	# �pilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra
			

F_defiler:
#entree : a0 l'adresse de la file
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	
	# corps
	lw t0 0(a0)	# t0 = l'indice de la tete de la file
	
	# si la t�te est d�j� � l'indice taille - 1 :
	lw t1 taille
	addi t1 t1 -1
	beq t0 t1 tete_en_fin_de_file
	
	#sinon:
	addi t0 t0 1	# on incremente l'indice de la tete
	sw t0 0(a0)
	j end_defiler
	
	tete_en_fin_de_file:	# La nouvelle tete se trouve au debut de la file
		li t1 2
		sw t1 0(a0)
		j end_defiler
	
	end_defiler:	# �pilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		addi sp sp 12
		jr ra
		

F_valeurIndice:
# entr�es : a0 le tableau et a1 un entier
	# prologue
	addi sp sp -20
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	
	# corps
	mv t1 a0		# t1 = tableau a0 temporaire
	lw t4 taille 
	
	lw t0 0(a0)		# t0 = indice de la t�te
	beqz a1 cas1		# Si a1 vaut 0, on passe au cas 1
	
	# Calcul de la taille effective de la file
	lw t2 4(a0)		# t2 = indice de la queue
	li t3 -1
	mul t3 t0 t3		# t3 = - indice de la t�te
	add t3 t2 t3		# t3 = indice de la queue - indice de la t�te
	addi t3 t3 1		# On ajuste le r�sultat pour qu'il soit correcte
	bgtz t3 aucun_ajustement_a_faire	# Si la l'indice de la queue est sup�rieur � l'indice de la t�te, la taille est bien t3
	
	# Sinon, la queue se trouve avant la t�te et on doit ajouter (taille - 2) � t3
	add t3 t3 t4
	addi t3 t3 -2		# On ajoute taille-2 � t3
	
	aucun_ajustement_a_faire:
	
	addi t3 t3 -1		# t3 repr�sente n. On cherche � comparer a1 � n-1. D'o� cette d�cr�mentation
	beq a1 t3 cas2		# Si a1 vaut la taille effective - 1 de la file, on passe au cas 2
	
	j cas3			# Si a1 est entre les deux, on passe au cas 3

	cas1:		
		loop_cas1:		# parcours de t1 juqu'� l'indice de la t�te
			addi t1 t1 4		
			addi t0 t0 -1
			bnez t0 loop_cas1
		lw a0 0(t1)		# On stocke la valeur de la t�te dans a0
		j end_valeurIndice
		
	cas2:
		loop_cas2:		# parcours de a0 juqu'� l'indice de la queue
			addi t1 t1 4		
			addi t2 t2 -1
			bnez t2 loop_cas2
		lw a0 0(t1)		# On stocke la valeur de la queue dans a0
		j end_valeurIndice
		
	cas3:
		add t2 t0 a1		# t2 = indice de la t�te + a1
		addi t4 t4 -1		# t4 = taille - 1
		bgt t2 t4 retour_debut_cas3	# si t2 est au del� de l'espace de la pile, on y enl�ve (taille - 2)
		
		loop_cas3:		# On parcourt la file
			addi t1 t1 4		
			addi t2 t2 -1
			bnez t2 loop_cas3
		lw a0 0(t1)		# On stocke la valeur dans a0
		j end_valeurIndice
		
		retour_debut_cas3:
			addi t4 t4 -1	# t4 = taille - 2
			sub t2 t2 t4 	# t2 = indice de la t�te + a1 - taille - 2
			j loop_cas3
	
	end_valeurIndice:	# �pilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra		


F_contient:
# entr�es a0 un tableau et a1 un pixel
	# prologue
	addi sp sp -20
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	
	# corps
	mv t1 a0		# t1 = tableau a0 temporaire
	lw t0 0(a0)		# t0 = l'indice de la t�te
	lw t2 4(a0)		# t2 = l'indice de la queue
	
	blt t2 t0 cas2_contient	
	
	# parcours de t1 de la t�te � la queue:
	loop_contient_1:			# parcours de t1 juqu'� l'indice de la t�te
		addi t1 t1 4		
		addi t0 t0 -1
		bnez t0 loop_contient_1
		
	lw t0 0(a0)
	addi t0 t0 -1
	loop_contient_2:
		lw t3 0(t1)
		beq t3 a1 contient_vrai		# test si la case actuelle � la valeur a1
		addi t1 t1 4
		addi t2 t2 -1
		bne t2 t0 loop_contient_2
	
	j contient_faux			
	
	cas2_contient:
		addi t1 t1 8
		addi t2 t2 -2
		loop_contient_cas2_queue:		# parcours de a0 juqu'� l'indice de la queue
			lw t3 0(t1)	
			beq t3 a1 contient_vrai		# test si la case actuelle � la valeur a1
			addi t1 t1 4		
			addi t2 t2 -1
			bgez t2 loop_contient_cas2_queue
		
		mv t1 a0
		lw t0 0(a0)		# t0 = indice de la t�te
		loop_contient_cas2_tete:	# parcours de t1 juqu'� l'indice de la t�te
			addi t1 t1 4		
			addi t0 t0 -1
			bnez t0 loop_contient_cas2_tete
		
		lw t0 0(a0)		
		lw t2 taille
		loop_contient_cas2_tete_2:
			lw t3 0(t1)		
			beq t3 a1 contient_vrai		# test si la case actuelle � la valeur a1
			addi t1 t1 4
			addi t2 t2 -1
			bne t2 t0 loop_contient_cas2_tete_2
			
		j contient_faux			
	
	contient_vrai:
		li a0 1
		j end_contient
		
	contient_faux:
		li a0 0
		j end_contient
		
	end_contient:	# epilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra	
		
				
F_lister:
#entr�e : a0 un tableau	
	# prologue
	addi sp sp -24
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	sw t6 20(sp)
	
	# corps
	mv t1 a0		# t1 = tableau a0 temporaire
	mv t6 a0		# t6 = tableau a0 temporaire (pour la deuxi�me partie du deuxi�me cas)
	lw t0 0(a0)		# t0 = l'indice de la t�te
	lw t2 4(a0)		# t2 = l'indice de la queue
	
	blt t2 t0 cas2_lister	# Si la queue est avant la t�te, on passe au cas 2
	
	loop_lister_cas1:		# parcours de t1 juqu'� l'indice de la t�te
		addi t1 t1 4		
		addi t0 t0 -1
		bnez t0 loop_lister_cas1
	
	lw t0 0(a0)
	loop_affiche_cas1:	# parcours de t1 de la t�te � la queue en affichant l'�l�ment
		lw a0 0(t1)	
		li a7 1
		ecall
		
		la a0 space
		li a7 4
		ecall
		
		addi t1 t1 4
		addi t2 t2 -1
		ble t0 t2 loop_affiche_cas1
	
	j end_lister
	
	cas2_lister:
		loop_lister_cas2_tete:	# parcours de t1 juqu'� l'indice de la t�te
			addi t1 t1 4		
			addi t0 t0 -1
			bnez t0 loop_lister_cas2_tete
		
		lw t0 0(a0)		
		lw t2 taille
		loop_lister_cas2_tete_2:	# parcours de t1 de la t�te � la fin de la file en affichant l'�l�ment
			lw a0 0(t1)		
			li a7 1
			ecall
			
			la a0 space
			li a7 4
			ecall
			
			addi t1 t1 4
			addi t2 t2 -1
			bne t2 t0 loop_lister_cas2_tete_2
			
		lw  t0 4(t6)
		addi t6 t6 8
		li t3 2
		loop_lister_cas2_queue:		# parcours de t6 du d�but de la file � la queue en affichant l'�l�ment
			lw a0 0(t6)
			li a7 1
			ecall
			
			la a0 space
			li a7 4
			ecall
			
			addi t6 t6 4
			addi t3 t3 1
			ble t3 t0 loop_lister_cas2_queue
			
		j end_lister
			
		
	end_lister: 	#epilogue
		la a0 return
		li a7 4
		ecall
		
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		lw t3 20(sp)
		addi sp sp 24
		jr ra
		
		

main: 
	jal F_creer
	mv t0 a0
	jal F_lister
	mv a0 t0
	li a1 10
	jal F_enfiler
	mv a0 t0
	jal F_lister
	mv a0 t0
	li a1 4
	jal F_enfiler
	mv a0 t0
	li a1 9
	jal F_enfiler
	mv a0 t0
	li a1 3
	jal F_enfiler
	mv a0 t0
	jal F_lister
	mv a0 t0
	jal F_defiler
	mv a0 t0
	jal F_lister
	
	mv a0 t0
	li a1 7
	jal F_enfiler
	mv a0 t0
	jal F_lister
	
	mv a0 t0
	jal F_defiler
	mv a0 t0
	jal F_defiler
	mv a0 t0
	jal F_defiler
	mv a0 t0
	jal F_lister
	
	mv a0 t0
	li a1 1
	jal F_valeurIndice
	
	mv a0 t0
	li a1 8
	jal F_enfiler
	
	
	mv a0 t0
	jal F_lister
	
	mv a0 t0
	li a1 11
	jal F_enfiler
	
	mv a0 t0
	jal F_lister
	
	mv a0 t0
	li a1 11
	jal F_contient
	
	j end
	
	mv a0 t0
	li a1 3
	jal F_valeurIndice
	
	mv a0 t0
	li a1 2
	jal F_contient
	
	j end
	
	mv a0 t0
	jal F_lister
	mv a0 t0
	li a1 12
	jal F_enfiler
	mv a0 t0
	li a1 3
	jal F_enfiler
	mv a0 t0
	jal F_lister
	mv a0 t0
	jal F_defiler
	mv a0 t0
	jal F_lister
	
	
	
end: 
	li a7 10
	ecall
