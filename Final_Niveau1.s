.data
    I_largeur: .word 0 		# Largeur de l'image en nombre d'Unité
    I_hauteur: .word 0		# Hauteur de l'image en nombre d'Unités
    I_buff: .word 0 		# Pointeur vers la mémoire image 
    tableau_obstacles: .word 0x00000000	# adresse du tableau qui contiendra les obstacles
    nombre_obstacles: .word 0		# taille du tableau sus-mentionné
    position_serpent: .word 0x10010000      	# Position initiale du serpent 
    position_nourriture: .word 0x10010000       # Position initiale de la nourriture 
    message_manger: .string "Miam! Vous avez mangé la nourriture!\n"
    message_fin: .string "Jeu terminé!\n"
    
    
    firstAddress:  .word 0x10040000  # Adresse de départ de la section de mémoire
    
    image_width: .word 512 	# Largeur de l'image en pixels
    image_height: .word 512 	# Hauteur de l'image en pixels
	
    unit_width: .word 32 	# Largeur d'une Unit en pixels
    unit_height: .word 32	# Hauteur d'une Unit en pixels
	
    
    # assez explicite je pense:
    redcolor: .word 0x00ff0000
    bluecolor: .word 0x000000ff
    greencolor: .word 0x0000ff00
    blackcolor: .word 0x00000000
    
    .eqv RCR, 0xffff0000   # associer un nom à une valeur constante 
    .eqv RDR, 0xffff0004
 
       
.text

LancerJeu:    
    jal initArene				# Remplis les informations essentielles de l'arène (I_largeur, I_hauteur, I_buff)
    li a0 5 				    	# Choix arbitraire du nombre d'obstacles dans l'arène
    jal initObstacles				# Renvoie dans a0 l'adresse vers un tableau contenant les obstacles et dans a1 sa taille
    sw a0 tableau_obstacles t0			# On garde ces informations en mémoire
    sw a1 nombre_obstacles t1
    jal afficheObstacles			# Affiche les obstacles
    jal genererNourriture                   	# Génère la première nourriture et l'affiche
    jal initialiserSerpent			# Affiche le serpent en haut à gauche de l'arène (s'il est entouré d'obstacles, tant pis)
    
BoucleJeu:
    jal verifierClavier                      # Vérifie les entrées du clavier 
    jal verifierCollisionNourriture          # Vérifie si le serpent a atteint la nourriture
    jal verifierCollisionObstacle	     # Vérifie si le serpent entre en collision avec un obstacle
    j BoucleJeu                              
    

initArene: 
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
    
    # Calcul de la largeur de l'image en nombre d'Unites
    lw t0, image_width
    lw t1, unit_width

    divu t0, t0, t1    
    lw t1, I_largeur    
    sw t0, I_largeur, t5	# On stocke le résultat en mémoire

    # Calcul de la hauteur de l'image en nombre d'Unites
    lw t2, image_height
    lw t3, unit_height

    divu t2, t2, t3    
    sw t2, I_hauteur, t6	# On stocke le résultat en mémoire

    # Calcul de la taille de la mémoire image (en octets)
    lw t4, I_largeur
    lw t5, I_hauteur
    mul t4, t4, t5	# t5 = Nombre de cases = 4 x (largeur x hauteur)
    slli t4, t4, 2	# On veut 4 octets par case, donc on multiplit par 4

    mv a0, t4   	# Allocation de l'espace avec un appel système
    li a7, 9
    ecall
    
    sw a0, I_buff, t6   # Sauvegarder l'adresse allouée dans I_buff
    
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
    ret


initObstacles:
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
	addi t1, t1, -1		# t1 = largeur en units - 1

	lw t2, I_hauteur	
	addi t2, t2, -1		# t2 = hauteur en units - 1
	
	# nombre de units sur les bords
	slli t3, t1, 1 		# t3 = 2*largeur
	slli t4, t2, 1		# t4 = 2*hauteur
	add t5, t3, t4		# t5 = 2*largeur + 2*hauteur
		
	# création du tableau
	add a0, a0, t5		# a0 = longueur du tableau = t5
	
	mv s0 a0		# On garde en mémoire la taille du tableau pour pouvoir la renvoyer plus tard
	
	li a7, 9		# Allocation mémoire avec un appel système	
	ecall
	
	mv t6, a0 		# t6 = adresse du début du tableau
	mv t5, a0		# t5 = adresse du début du tableau, qu'on modifiera par la suite
	
	
	# remplissage du tableau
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
		beq t0, zero, end_init_obstacles
		li a0 3		
		mv a1 t2
		li a7 42
		ecall		# a0 = ordonnée aléatoire entre 0 et hauteur en units - 3
		
		mv t3 a0
		addi t3, t3, 1	# t3 = ordonnée aléatoire entre 1 et hauteur en units - 2
		
		li a0 3		
		mv a1 t1
		li a7 42
		ecall		# a0 = abscisse aléatoire entre 0 et largeur en units - 3
		
		mv a1 t3	
		addi a0, a0, 1	# a0 = abscisse aléatoire entre 1 et largeur en units - 2
		jal I_coordToAdresse
		sw a0, 0(t5)	# On stocke l'adresse du pixel généré dans le tableau
		addi t5, t5, 4
		addi t0, t0, -1
		j rand_loop
	
	# épilogue		
	end_init_obstacles:	# libération de la pile et retour à la fonction appelante
		mv a0 t6
		mv a1 s0
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		lw t4 20(sp)
		lw t5 24(sp)
		lw t6 28(sp)
		addi sp sp 32
		ret 

   
afficheObstacles:
#entrées : a0 un tableau de pixels et a1 un entier
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	
	mv t0 a0
	mv t1 a1
	lw a2 redcolor	# a2 représente la couleur rouge
	
	# On parcourt le tableau et on colorie chaque pixel en rouge
	loop_afficher:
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

initialiserSerpent:
    # prologue
    addi sp sp -8
    sw ra 0(sp)
    sw t0 4(sp)
    
    li a0 1		# a0 = abscisse du serpent = 1
    li a1 1		# a0 = ordonnée du serpent = 1
    lw a2 greencolor	# on le colorie en vert
    jal I_plot
    sw a0 position_serpent t0	# on stocke sa position dans la mémoire
    
    # épilogue
    lw ra 0(sp)
    lw t0 4(sp)
    addi sp sp 8
    ret
    

genererNourriture:
	# prologue
	addi sp sp -24
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	sw t4 20(sp)
	
	regenererNourriture: 	# Au cas où la nourriture générée initialement n'est pas atteignable
	
	# On charge les obstacles en mémoires pour savoir si la nourriture que l'on va placer se trouve à un endroit atteignable
	lw t5 tableau_obstacles		
	lw t6 nombre_obstacles
	
	lw t0 I_largeur
	addi t0 t0 -3		# t0 = largeur - 3
	lw t1 I_hauteur
	addi t1 t1 -3		# t0 = hauteur - 3
	
	li a0 3	 	# 3 est un nombre arbitraire
	mv a1 t1	
	li a7 42	# Appel système générant un nombre aléatoire a0 entre 0 et hauteur - 3 
	ecall		
		
	mv t3 a0	
	addi t3, t3, 1	# t3 = ordonnée aléatoire entre 1 et hauteur - 2
		
	li a0 3		# 3 est un nombre arbitraire	
	mv a1 t0
	li a7 42	# Appel système générant un nombre aléatoire a0 entre 0 et largeur - 3
	ecall
		
	mv a1 t3	# a1 = ordonnée aléatoire entre 1 et hauteur - 2
	addi a0, a0, 1	# a0 = abscisse  aléatoire entre 1 et largeur - 2
	jal I_coordToAdresse
	sw a0 position_nourriture t4	# on stocke dans la mémoire l'adresse du pixel aléatoire
	
	mv a2 a0	# a2 notre pixel généré aléatoirement
	mv a0 t5	# a0 le tableau d'obstacles
	mv a1 t6	# a1 le nombre d'obstacles
	jal comparer_obstacles	# On compare les éléments du tableau avec notre pixel
	
	# Si la nourriture générée se trouve sur un obstacle, on recommence
	bgtz a0 regenererNourriture
	
	# Sinon, on l'affiche en bleu
	mv a0 a2
	jal I_adresseToCoord
	lw a2 bluecolor
	jal I_plot
	
	# épilogue
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)
	lw t2 12(sp)
	lw t3 16(sp)
	lw t4 20(sp)
	addi sp sp 24	
	ret
	
comparer_obstacles:
# entrées: a0 un tableau de pixels, a1 sa taille et a2 un pixel
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)	
	
	# corps
	mv t0 a0
	loop_contient:			# On parcourt le tableau
		lw t1 0(t0)
		beq t1 a2 contient_vrai	# On compare le i-ème élément du tableau avec a2
		addi t0 t0 4
		addi a1 a1 -1
		bgtz a1 loop_contient
	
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

verifierCollisionNourriture:
    # prologue
    addi sp sp -12
    sw ra 0(sp)
    sw t0 4(sp)
    sw t1 8(sp)
    
    # On charge les positions du serpent et de la nourriture
    lw t0, position_serpent                  
    lw t1, position_nourriture   
               
    # On vérifie si le serpent mange la nourriture
    beq t0, t1, collisionDetectee            
    
    # épilogue
    lw ra 0(sp)
    lw t0 4(sp)
    lw t1 8(sp)	
    addi sp sp 12
    ret

collisionDetectee: 
    addi sp sp -4
    sw ra 0(sp)
    
    # Affiche un message quand le serpent mange la nourriture
    la a0, message_manger                   
    li a7, 4                                 
    ecall     
                                   
    # Génère une nouvelle nourriture
    jal genererNourriture    
                   
    lw ra 0(sp)	
    addi sp sp 4
    ret

verifierCollisionObstacle:
	# prologue
	addi sp sp -4
	sw ra 0(sp)
	
	# On charge les positions du serpent et des obstacles
	lw a2, position_serpent
	lw a0, tableau_obstacles
	lw a1, nombre_obstacles 
	
	# On vérifie si le serpent est sur un obstacle
	jal comparer_obstacles
	
	# Si c'est le cas : Fin de partie
	bgtz a0 FinSerpent
	
	# épilogue	
	lw ra 0(sp)	
	addi sp sp 4
	ret


verifierClavier: 
    # prologue
    addi sp, sp, -8
    sw ra, 0(sp)
    sw t0, 4(sp)

    attente:        
    lw a1, RCR		# on attend qu'une touche ait été pressée
    beqz a1, attente
    
    # On actualise la position du serpent en fonction de l'entrée
    lw t0, RDR			# On charge la touche pressée dans t0		
    li a0 'd'
    beq t0, a0, Droite                   # Vérifie si la touche 'd' est pressée
    li a0 'z'
    beq t0, a0, Haut                        # Vérifie si la touche 'z' est pressée
    li a0 's'
    beq t0, a0, Bas                         # Vérifie si la touche 's' est pressée
    li a0 'q'
    beq t0, a0, Gauche                      # Vérifie si la touche 'q' est pressée
    
    suite_verif:
    # On dessine le serpent en vert à sa nouvelle coordonnée
    lw a0 position_serpent
    jal I_adresseToCoord
    lw a2 greencolor 
    jal I_plot
    
    # épilogue
    lw ra, 0(sp)
    lw t0, 4(sp)    
    addi sp, sp, 8
    ret

Droite:    
    # On commence par effacer le serpent de sa position actuelle
    jal effacer_serpent
    
    # On incrémente de 4 l'adresse du serpent (ce qui fait qu'il se retrouve sur la case de droite)
    lw t0, position_serpent
    addi t0 t0 4		
    sw t0 position_serpent t1    # On stocke sa nouvelle position            
    j suite_verif

Haut:  
    # On commence par effacer le serpent de sa position actuelle  
    jal effacer_serpent
    
    # On passe par les coorodnnées pour le faire aller 1 case au dessus
    lw a0, position_serpent  
    jal I_adresseToCoord
    addi a1 a1 -1
    jal I_coordToAdresse
    sw a0 position_serpent t1  	# On stocke sa nouvelle position  
    j suite_verif

Bas:   
    # On commence par effacer le serpent de sa position actuelle 
    jal effacer_serpent
    
    # On passe par les coorodnnées pour le faire aller 1 case au dessus
    lw a0, position_serpent  
    jal I_adresseToCoord
    addi a1 a1 1
    jal I_coordToAdresse
    sw a0 position_serpent t1  	# On stocke sa nouvelle position    
    j suite_verif

Gauche:  
    # On commence par effacer le serpent de sa position actuelle  
    jal effacer_serpent
    
    # On décrémente de 4 l'adresse du serpent (ce qui fait qu'il se retrouve sur la case de gauche)
    lw t0, position_serpent  
    addi t0 t0 -4
    sw t0 position_serpent t1  	# On stocke sa nouvelle position   
    j suite_verif
    
effacer_serpent:	# Efface (colorie en noir) la position actuelle du serpent
	addi sp sp -4
	sw ra 0(sp)
	
	lw a0 position_serpent
	jal I_adresseToCoord
	lw a2 blackcolor 
	jal I_plot
	
	lw ra 0(sp)
	addi sp sp 4
	ret
    
I_coordToAdresse:
    # Sauvegarde les registres temporaires dans la pile
    addi sp, sp, -16
    sw ra, 0(sp)
    sw t0, 4(sp)
    sw t1, 8(sp)
    sw t3, 12(sp)

    # Récupèrer les coordonnées x et y
    mv t0, a0  # t0 = x
    mv t1, a1  # t1 = y

    # Charge la largeur de l'image Units (I_largeur)
    lw t3, I_largeur

    # Calcule l'adresse de l'entier associé au pixel (Unit) à  partir de x et y
    mul t1, t1, t3
    add t0, t0, t1  # t0 = x + y*I_largeur

    # Adresse de l'entier dans la mémoire image
    lw a0, firstAddress    # Adresse de début de la mémoire image
    slli t0, t0, 2  # Multiplier x + y*I_largeur par 4 (taille d'un entier en octets)
    add a0, a0, t0  # Adresse de la position dans la mémoire
    
    
    # Restauration des registres temporaires depuis la pile
    lw ra, 0(sp)
    lw t0, 4(sp)
    lw t1, 8(sp)
    lw t3, 12(sp)    
    addi sp, sp, 16
    ret
              

I_adresseToCoord:
    # Sauvegarde les registres temporaires dans la pile
    addi sp, sp, -16
    sw ra, 0(sp)
    sw t0, 4(sp)
    sw t1, 8(sp)
    sw t3, 12(sp)
    
    # t0 = adresse - Adresse de début de la mémoire image
    mv t0, a0
    lw t1, firstAddress 
    sub t0, t0, t1

    # t0 = (adresse - Adresse de début de la mémoire image) / 4 (taille d'un entier en octets)
    srli t0, t0, 2

    # Charge la largeur de l'image Units (I_largeur)
    lw t3, I_largeur

    # t1 = (adresse - Adresse de début de la mémoire image) % I_largeur (reste de la division)
    rem t1, t0, t3
    
    # t0 = (adresse - Adresse de dÃ©but de la mémoire image) / I_largeur (quotient de la division)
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
    ret
    
    
I_plot:
    # Sauvegarde des registres temporaires dans la pile
    addi sp, sp, -4
    sw ra, 0(sp)
   
    # Appel de la fonction I_coordToAdresse pour obtenir l'adresse de l'entier associé au pixel
    jal I_coordToAdresse

    # L'adresse de l'entier dans la mémoire image est maintenant dans a0
    # Stocke la couleur à  l'adresse calculée
    sw a2, 0(a0)

    lw ra, 0(sp)
    addi sp, sp, 4
    jr ra

FinSerpent:
    la a0, message_fin                  
    li a7, 4                                 
    ecall		# Appel système pour afficher un message
    
    li a7, 10
    ecall		# Appel système pour finir l'exécution 
