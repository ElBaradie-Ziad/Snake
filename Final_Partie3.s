.data
image_width: .word 512 	# Largeur de l'image en pixels
image_height: .word 512 # Hauteur de l'image en pixels

unit_width: .word 32 	# Largeur et Hauteur d'un Unit en pixels
unit_height: .word 32	# Hauteur d'un Unit en pixels

I_largeur: .word 0 	# Largeur de l'image en nombre d'Unités
I_hauteur: .word 0	# Hauteur de l'image en nombre d'Unités

I_buff: .word 0 	# Pointeur vers la mémoire image

redcolor: .word 0x00ff0000
bluecolor: .word 0x000000ff

firstAddress:  .word 0x10040000  # Adresse de départ de la section de mémoire

.text

j main 

#   Sortie : Ecrit dans I_buff les adresses mémoire allouées dans le heap                          
I_creer:  
    # prologue
    addi sp, sp, -32
    sw ra, 0(sp)
    sw t0, 4(sp)
    sw t1, 8(sp)
    sw t2, 12(sp)
    sw t3, 16(sp)
    sw t4, 20(sp)
    sw t5, 24(sp)
    sw t6, 28(sp)
    
    # Question 2 : --------------------------------------------------------------
    
    # Calcul de la largeur de l'image en nombre d'Unites
    lw t0, image_width
    lw t1, unit_width

    # Calculer la largeur de l'image en nombre d'Unites
    divu t0, t0, t1    
    lw t1, I_largeur    
    sw t0, I_largeur, t1	# On stocke le résultat en mémoire

    # Calcul de la hauteur de l'image en nombre d'Unites
    lw t2, image_height
    lw t3, unit_height

    # Calculer la hauteur de l'image (en nombre d'UnitÃ©s)
    divu t2, t2, t3    
    sw t2, I_hauteur, t3	# On stocke le résultat en mémoire

    # Question 3: ---------------------------------------------------------------
    
    # Calcul de la taille de la mémoire image (en octets)
    lw t4, I_largeur
    lw t5, I_hauteur
    mul t4, t4, t5	# t5 = Nombre de cases = 4 x (largeur x hauteur)
    slli t4, t4, 2	# On veut 4 octets par case, donc on multiplit par 4

    mv a0, t4   	# Allocation de l'espace avec un appel système
    li a7, 9
    ecall
    sw a0, I_buff, t1  	# Sauvegarder l'adresse allouée dans I_buff

    # épilogue
    lw ra, 0(sp) 
    lw t0, 4(sp) 
    lw t1, 8(sp)
    lw t2, 12(sp)
    lw t3, 16(sp) 
    lw t4, 20(sp)
    lw t5, 24(sp)
    lw t6, 28(sp)    
    addi sp, sp, 32
    jr ra



# QUESTION 4 : 

#Paramètres :  x (a0)  & y (a1)    
#Sortie : adresse (a0)
I_coordToAdresse:
    # Sauvegarde des registres temporaires dans la pile
    addi sp, sp, -32
    sw ra, 0(sp)
    sw t0, 4(sp)
    sw t1, 8(sp)
    sw t2, 12(sp)
    sw t3, 16(sp)
    sw t4, 20(sp)
    sw t5, 24(sp)
    sw t6, 28(sp)

    # Récupérer les coordonnées x et y
    mv t0, a0  # t0 = x
    mv t1, a1  # t1 = y

    # Charger la largeur de l'image Units (I_largeur)
    lw t3, I_largeur

    # Calculer l'adresse de l'entier associé au pixel (Unit) à  partir de x et y
    mul t1, t1, t3
    add t0, t0, t1  # t0 = x + y*I_largeur

    # Adresse de l'entier dans la mémoire image
    lw a0, firstAddress    # Adresse de début de la mémoire image
    slli t0, t0, 2  # Multiplier x + y*I_largeur par 4 (taille d'un entier en octets)
    add a0, a0, t0  # Adresse de la position dans la mémoire
    
    
    # Restaurationdles registres temporaires depuis la pile
    lw ra, 0(sp)
    lw t0, 4(sp)
    lw t1, 8(sp)
    lw t2, 12(sp)
    lw t3, 16(sp)
    lw t4, 20(sp)
    lw t5, 24(sp)
    lw t6, 28(sp)    
    addi sp, sp, 32
    jr ra


# QUESTION 5 :

#  Paramètre :  adresse (a0)              
#  Sortie : x (a0) & y (a1)                
I_adresseToCoord:
    # Sauvegarde des registres temporaires dans la pile
    addi sp, sp, -16
    sw ra, 0(sp)
    sw t0, 4(sp)
    sw t1, 8(sp)
    sw t3, 12(sp)
    
    # t0 = adresse - Adresse de début de la mémoire image
    mv t0, a0
    lw t1, firstAddress 
    sub t0, t0, t1

    # t0 = (adresse - Adresse de dÃ©but de la mÃ©moire image) / 4 (taille d'un entier en octets)
    srli t0, t0, 2

    # Charge la largeur de l'image Units (I_largeur)
    lw t3, I_largeur

    # t1 = (adresse - Adresse de début de la mémoire image) % I_largeur (reste de la division)
    rem t1, t0, t3
    
    # t0 = (adresse - Adresse de début de la mémoire image) / I_largeur (quotient de la division)
    div t0, t0, t3

    # Remet les valeurs dans les registres de sortie
    mv a0, t1  # x = t1
    mv a1, t0  # y = t0

    # Restauration des registres temporaires depuis la pile
    lw ra, 0(sp)
    lw t0, 4(sp)
    lw t1, 8(sp)
    lw t3, 12(sp)
    addi sp, sp, 16
    jr ra



# QUESTION 6

#Paramètres : x (a0), y (a1), couleur (a2)    
#Sortie : Ecriture dans le heap pour dessiner 
I_plot:
    # Sauvegarde des registres temporaires dans la pile
    addi sp, sp, -4
    sw ra, 0(sp)
   
    # Appel de la fonction I_coordToAdresse pour obtenir l'adresse de l'entier associé au pixel
    jal I_coordToAdresse

    # L'adresse de l'entier dans la mémoire image est maintenant dans a0
    # Stocke la couleur à l'adresse calculée
    sw a2, 0(a0)

    # Restauration des registres temporaires depuis la pile
    lw ra, 0(sp)
    addi sp, sp, 4
    jr ra
                  
                  
#----------------------------------------------------------------------------------------
#----------------Pour la suite, on représentera un pixel par une adresse-----------------
#----------------------------------------------------------------------------------------


# QUESTION 8 :

O_creer: #aO l'entier en argument correspondant au nombre d'obstacles à placer
	# prologue
	addi sp sp -32
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	sw t4 20(sp)
	sw t5 24(sp)
	sw t6 28(sp)
						
									
	mv t0 a0		# t0 le nombre d'obstacles
	
	lw t1, I_largeur	
	addi t1, t1, -1		# t1 = longueur en units - 1

	lw t2, I_hauteur	
	addi t2, t2, -1		# t2 = hauteur en units - 1
	
	# Calcul du nombre de units sur les bords
	slli t3, t1, 1 		# t3 = 2*largeur
	slli t4, t2, 1		# t4 = 2*hauteur
	add t5, t3, t4		# t5 = 2*largeur + 2*hauteur
		
	# création du tableau avec un appel système
	add a0, a0, t5		# a0 la longueur du tableau
	li a7, 9		
	ecall
	
	mv t6, a0 		# t6 = adresse du début du tableau
	mv t5, a0		# t5 = adresse du début du tableau, qu'on modifiera par la suite	
	
	# remplissage du tableau:	
	li t3, 0		# abscisse = 0
	
	# loops remplissage
	li a1, 0		# ordonnée = 0
	border_top:
		mv a0, t3
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller à la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (abscisse += 1)
		ble t3, t1, border_top
		
	
	li t3, 0		# abscisse = 0
	mv a1, t1		# ordonnée = largeur en units - 1
	border_bottom:
		mv a0, t3
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller à la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (abscisse += 1)
		ble t3, t1, border_bottom
	
	li t3, 1		# ordonnée = 1
	border_left:		
		mv a1, t3
		li a0, 0	# abscisse = 0
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller à la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (ordonnée += 1)
		blt t3, t2, border_left 
		
	li t3, 1		# ordonnée = 1
	border_right:
		mv a1, t3
		mv a0, t2	# abscisse = hauteur en units - 1
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller à la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (ordonnée += 1)
		blt t3, t2, border_right
		
	
	# pixels choisis au hasard dans l'arène
	
	addi t1, t1 , -2 	# t1 = longueur en units - 3
	addi t2, t2 , -2	# t2 = hauteur en units - 3
	
	rand_loop:
		beq t0, zero, end_O_creer
		li a0 3		# 3 : nombre arbitraire
		mv a1 t2
		li a7 42
		ecall		# a0 = ordonnée aléatoire entre 0 et hauteur en units - 3
		
		mv t3 a0
		addi t3, t3, 1	# t3 = ordonnée aléatoire entre 1 et hauteur en units - 2
		
		li a0 3		# 3 : nombre arbitraire
		mv a1 t1
		li a7 42
		ecall		# a0 = abscisse aléatoire entre 0 et largeur en units - 3
		
		mv a1 t3	
		addi a0, a0, 1	# a0 = abscisse aléatoire entre 1 et longueur en units - 2
		jal I_coordToAdresse
		sw a0, 0(t5)	# On stocke l'adresse du pixel généré dans le tableau
		addi t5, t5, 4
		addi t0, t0, -1
		j rand_loop
			
	end_O_creer:	# libération de la pile et retour à la fonction appelante
		mv a0 t6
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		lw t4 20(sp)
		lw t5 24(sp)
		lw t6 28(sp)
		addi sp sp 32
		jr ra	 	 	
	
	
# QUESTION 9 : 
O_afficher:
#entrées : a0 un tableau de pixels et a1 sa taille
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	
	mv t0 a0
	mv t1 a1
	lw a2 redcolor	# a2 représente la couleur rouge
	
	loop_afficher:		# On parcourt le tableau et on colorie chaque pixel en rouge
		lw a0 0(t0)
		jal I_adresseToCoord
		jal I_plot
		addi t0 t0 4
		addi t1 t1 -1
		bgtz t1 loop_afficher
	
	# épilogue	
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)	
	addi sp sp 12
	ret
	

	
# QUESTION 10 :	
O_contient:
# entrées: a0 un tableau de pixels, a1 sa taille et a2 un pixel
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)	
	
	mv t0 a0
	loop_contient:			# On parcourt le tableau
		lw t1 0(t0)
		beq t1 a2 contient_vrai	# On compare le i-ème élément du tableau avec a2
		addi t0 t0 4
		addi a1 a1 -1
		bgez a1 loop_contient
	
	contient_faux:			# Si a2 n'appartient pas à a0, on retourne 0 dans a0
		li a0 0
		j end_contient
	
	contient_vrai:			# Si a2 appartient à a0, on retourne 1 dans a0
		li a0 1
		j end_contient
		
	end_contient: # épilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)	
		addi sp sp 12
		ret


main:  
    
    jal I_creer
    
    mv t0 a0
    li a0 5
    jal O_creer
    mv t1 a0    
    
    mv a0 t1
    li a1 65
    jal O_afficher
    
    lw a2 bluecolor
    li a0 3 
    li a1 3
    jal I_plot    
    
    mv a0 t1
    li a1 65
    li a2 0x10040040
    jal O_contient
    

    
Fin_test:
    j exit  # jump to exit
   
    
exit :  
    li a7, 10
    ecall
