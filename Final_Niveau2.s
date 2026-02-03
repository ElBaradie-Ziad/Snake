.data
	I_largeur: .word 0 		# Largeur de l'image en nombre d'Unit�
	I_hauteur: .word 0		# Hauteur de l'image en nombre d'Unit�s
	I_buff: .word 0 		# Pointeur vers la m�moire image (placebo)
	tableau_obstacles: .word 0x00000000	# adresse du tableau qui contiendra les obstacles
	nombre_obstacles: .word 0		# taille du tableau sus-mentionn�
	position_serpent: .word 0x10010000	# Adresse de la file contenant les informations de position du serpent
	taille_serpent: .word 0			# Taille de la file repr�sentant le serpent
	position_nourriture: .word 0x10010000   # Position initiale de la nourriture 
	message_manger: .string "Miam! Vous avez mang� la nourriture!\n"
	message_fin: .string "Jeu termin�!\n"
    
    
	firstAddress:  .word 0x10040000  # Adresse de d�part de la section de m�moire
    
	image_width: .word 512 		# Largeur de l'image en pixels
	image_height: .word 512 	# Hauteur de l'image en pixels
	
	unit_width: .word 32 	# Largeur d'une Unit en pixels
	unit_height: .word 32	# Hauteur d'une Unit en pixels
	
    
	# assez explicite je pense:
	redcolor: .word 0x00ff0000
	bluecolor: .word 0x000000ff
	greencolor: .word 0x0000ff00
	blackcolor: .word 0x00000000
    
	.eqv RCR, 0xffff0000   # associer un nom � une valeur constante 
	.eqv RDR, 0xffff0004
 
       
.text

LancerJeu:    
	jal initArene				# Remplis les informations essentielles de l'ar�ne (I_largeur, I_hauteur, I_buff)
	li a0 5 				# Choix arbitraire du nombre d'obstacles dans l'ar�ne
	jal initObstacles			# Renvoie dans a0 l'adresse vers un tableau contenant les obstacles et dans a1 sa taille
	sw a0 tableau_obstacles t0		# On garde ces informations en m�moire
	sw a1 nombre_obstacles t1
	jal afficheObstacles			# Affiche les obstacles
	jal genererNourriture			# G�n�re la premi�re nourriture et l'affiche
	jal initialiserSerpent			# Initialise le serpent en haut � gauche de l'ar�ne (s'il est entour� d'obstacles, tant pis)
	jal afficherSerpent
    
BoucleJeu:
	jal verifierClavier                  	# V�rifie les entr�es du clavier 
	jal verifierCollisionNourriture      	# V�rifie si le serpent a atteint la nourriture
	jal verifierCollisionObstacle	     	# V�rifie si le serpent entre en collision avec un obstacle
	jal afficherSerpent			# Affiche le serpent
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
	sw t0, I_largeur, t5	# On stocke le r�sultat en m�moire

	# Calcul de la hauteur de l'image en nombre d'Unites
	lw t2, image_height
	lw t3, unit_height

	divu t2, t2, t3    
	sw t2, I_hauteur, t6	# On stocke le r�sultat en m�moire

	# Calcul de la taille de la m�moire image (en octets)
	lw t4, I_largeur
	lw t5, I_hauteur
	mul t4, t4, t5	# t5 = Nombre de cases = 4 x (largeur x hauteur)
	slli t4, t4, 2	# On veut 4 octets par case, donc on multiplit par 4

	mv a0, t4   	# Allocation de l'espace avec un appel syst�me
	li a7, 9
	ecall
    
	sw a0, I_buff, t6   # Sauvegarder l'adresse allou�e dans I_buff
	


	# �pilogue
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
		
	# cr�ation du tableau
	add a0, a0, t5		# a0 = longueur du tableau = t5
	
	mv s0 a0		# On garde en m�moire la taille du tableau pour pouvoir la renvoyer plus tard
	
	slli a0 a0 2
	
	li a7, 9		# Allocation m�moire avec un appel syst�me	
	ecall
	
	mv t6, a0 		# t6 = adresse du d�but du tableau
	mv t5, a0		# t5 = adresse du d�but du tableau, qu'on modifiera par la suite
	
	
	# remplissage du tableau
	li t3, 0		# abscisse = 0
	
	# loops remplissage
	li a1, 0		# ordonn�e = 0
	border_top:
		mv a0, t3
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller � la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (abscisse += 1)
		ble t3, t1, border_top
		
	
	li t3, 0		# abscisse = 0
	mv a1, t1		# ordonn�e = largeur en units - 1
	border_bottom:
		mv a0, t3
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller � la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (abscisse += 1)
		ble t3, t1, border_bottom
	
	li t3, 1		# ordonn�e = 1
	border_left:		
		mv a1, t3
		li a0, 0	# abscisse = 0
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller � la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (ordonn�e += 1)
		blt t3, t2, border_left 
		
	li t3, 1		# ordonn�e = 1
	border_right:
		mv a1, t3
		mv a0, t2	# abscisse = hauteur en units - 1
		jal I_coordToAdresse
		sw a0, 0(t5)
		addi t5, t5, 4 	# aller � la case suivante du tableau
		addi t3, t3, 1 	# s'occuper du pixel suivant (ordonn�e += 1)
		blt t3, t2, border_right
		
	
	# pixels choisis au hasard dans l'ar�ne
	
	addi t1, t1 , -2 	# t1 = longueur en units - 3
	addi t2, t2 , -2	# t2 = hauteur en units - 3
	
	rand_loop:
		beq t0, zero, end_init_obstacles
		li a0 3		
		mv a1 t2
		li a7 42
		ecall		# a0 = ordonn�e al�atoire entre 0 et hauteur en units - 3
		
		mv t3 a0
		addi t3, t3, 1	# t3 = ordonn�e al�atoire entre 1 et hauteur en units - 2
		
		li a0 3		
		mv a1 t1
		li a7 42
		ecall		# a0 = abscisse al�atoire entre 0 et largeur en units - 3
		
		mv a1 t3	
		addi a0, a0, 1	# a0 = abscisse al�atoire entre 1 et largeur en units - 2
		jal I_coordToAdresse
		sw a0, 0(t5)	# On stocke l'adresse du pixel g�n�r� dans le tableau
		addi t5, t5, 4
		addi t0, t0, -1
		j rand_loop
	
	# �pilogue		
	end_init_obstacles:	# lib�ration de la pile et retour � la fonction appelante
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
#entr�es : a0 un tableau de pixels et a1 un entier
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	
	mv t0 a0
	mv t1 a1
	lw a2 redcolor		# a2 repr�sente la couleur rouge
	
	# On parcourt le tableau et on colorie chaque pixel en rouge
	loop_afficher:
		lw a0 0(t0)
		jal I_adresseToCoord
		jal I_plot
		addi t0 t0 4
		addi t1 t1 -1
		bgtz t1 loop_afficher
	
	# �pilogue	
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)	
	addi sp sp 12
	ret   

initialiserSerpent:
	# prologue
	addi sp sp -16
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
    
	# Calcul de l'espace � allouer (nombre de cases atteignables * 4)
	lw a0 nombre_obstacles
    	lw t1 I_largeur
    	lw t2 I_hauteur
    	addi t1 t1 -1
    	addi t2 t2 -1
    	mul t1 t1 t2
    	add a0 a0 t1
    	slli a0 a0 2
    	
    	li a7 9
    	ecall				# allocation du tableau
    	
    	sw a0 position_serpent t1	# Stockage du tableau allou� en m�moire
    	
    	mv t0 a0    	
    	li a0 1
    	li a1 1
    	jal I_coordToAdresse
    	li t1 2
    	sw a0 8(t0) 			# initialisation de la premi�re case occup�e par le serpent (case (1,1))
    	sw t1 0(t0)			# initialisation des deux premi�res cases (t�te et queue) � l'indice de la premi�re case du serpent (2)
    	sw t1 4(t0)
    	
	# �pilogue
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)
	lw t2 12(sp)
	addi sp sp 16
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
	
	regenererNourriture: 	# Au cas o� la nourriture g�n�r�e initialement n'est pas atteignable
	
	# On charge les obstacles en m�moires pour savoir si la nourriture que l'on va placer se trouve � un endroit atteignable
	lw t5 tableau_obstacles		
	lw t6 nombre_obstacles
	
	lw t0 I_largeur
	addi t0 t0 -3		# t0 = largeur - 3
	lw t1 I_hauteur
	addi t1 t1 -3		# t0 = hauteur - 3
	
	li a0 3	 	# 3 est un nombre arbitraire
	mv a1 t1	
	li a7 42	# Appel syst�me g�n�rant un nombre al�atoire a0 entre 0 et hauteur - 3 
	ecall		
		
	mv t3 a0	
	addi t3, t3, 1	# t3 = ordonn�e al�atoire entre 1 et hauteur - 2
		
	li a0 3		# 3 est un nombre arbitraire	
	mv a1 t0
	li a7 42	# Appel syst�me g�n�rant un nombre al�atoire a0 entre 0 et largeur - 3
	ecall
		
	mv a1 t3	# a1 = ordonn�e al�atoire entre 1 et hauteur - 2
	addi a0, a0, 1	# a0 = abscisse  al�atoire entre 1 et largeur - 2
	jal I_coordToAdresse
	sw a0 position_nourriture t4	# on stocke dans la m�moire l'adresse du pixel al�atoire
	
	mv a2 a0	# a2 notre pixel g�n�r� al�atoirement
	mv a0 t5	# a0 le tableau d'obstacles
	mv a1 t6	# a1 le nombre d'obstacles
	jal comparer_obstacles	# On compare les �l�ments du tableau avec notre pixel
	
	# Si la nourriture g�n�r�e se trouve sur un obstacle, on recommence
	bgtz a0 regenererNourriture
	
	# Sinon, on l'affiche en bleu
	mv a0 a2
	jal I_adresseToCoord
	lw a2 bluecolor
	jal I_plot
	
	# �pilogue
	lw ra 0(sp)
	lw t0 4(sp)
	lw t1 8(sp)
	lw t2 12(sp)
	lw t3 16(sp)
	lw t4 20(sp)
	addi sp sp 24	
	ret
	
comparer_obstacles:
# entr�es: a0 un tableau de pixels, a1 sa taille et a2 un pixel
	# prologue
	addi sp sp -12
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)	
	
	# corps
	mv t0 a0
	loop_contient:			# On parcourt le tableau
		lw t1 0(t0)
		beq t1 a2 contient_vrai	# On compare le i-�me �l�ment du tableau avec a2
		addi t0 t0 4
		addi a1 a1 -1
		bgtz a1 loop_contient
	
	contient_faux:			# Si a2 n'appartient pas � a0, on retourne 0 dans a0
		li a0 0
		j end_contient
	
	contient_vrai:			# Si a2 appartient � a0, on retourne 1 dans a0
		li a0 1
		j end_contient
		
	end_contient: # �pilogue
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
    
	# On charge les positions de la t�te du serpent et de la nourriture
	lw t0, position_serpent
	lw t2 4(t0)
    
	loop_verif_nourriture:		# parcours de la file du serpent jusqu'� sa t�te (la queue de la file)
	    	addi t0 t0 4
	    	addi t2 t2 -1
	    	bnez t2 loop_verif_nourriture   
    	
	lw t2 0(t0)	          	# t2 = le pixel de la t�te du serpent     
    	lw t1, position_nourriture   
               
	# On v�rifie si le serpent mange la nourriture
	beq t2, t1, collisionDetectee            
    
	# �pilogue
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
                                   
	# G�n�re une nouvelle nourriture
	jal genererNourriture
    
	# On ajoute le pixel de la queue du serpent dans la file
	lw a0 position_serpent
	mv t0 a0
	lw a1 4(a0)
	loop_collision:		# parcours la file jusqu'au pixel de la t�te du serpent
	    	addi t0 t0 4
	    	addi a1 a1 -1
	    	bnez a1 loop_collision
    	
	lw a1 0(t0)     		
	jal augmentation_taille	# On incr�mente la taille du serpent y ajoutant le pixel a1
                   
	lw ra 0(sp)	
	addi sp sp 4
	ret

verifierCollisionObstacle:
	# prologue
	addi sp sp -4
	sw ra 0(sp)
	
	# On charge les positions du serpent et des obstacles
	lw a0, position_serpent
	lw a2 4(a0)
	
	loop_verif_obs:	# parcours de la file du serpent jusqu'� sa t�te
	    	addi a0 a0 4
	    	addi a2 a2 -1
	    	bnez a2 loop_verif_obs
	    	
	lw a2 0(a0)			# a2 = pixel de la t�te du serpent
	lw a0, tableau_obstacles
	lw a1, nombre_obstacles 
	
	# On v�rifie si le serpent est sur un obstacle
	jal comparer_obstacles
	
	# Si c'est le cas : Fin de partie
	bgtz a0 FinSerpent
	
	# �pilogue	
	lw ra 0(sp)	
	addi sp sp 4
	ret



    	
verifierClavier: 
	# prologue
	addi sp, sp, -8
	sw ra, 0(sp)
	sw t0, 4(sp)

	attente:        
	lw a1, RCR		# on attend qu'une touche ait �t� press�e
	beqz a1, attente
    
    
	lw t1 position_serpent
	lw t2 4(t1)
    
	loop_tete_serpent:			# parcours de la file jusqu'� la t�te du serpent
		addi t1 t1 4
		addi t2 t2 -1
		bnez t2 loop_tete_serpent
    	
	lw t6 0(t1)				# t6 = pixel de la t�te
	# On actualise la position du serpent en fonction de l'entr�e
	lw t0, RDR			# On charge la touche press�e dans t0		
	li a0 'd'
	beq t0, a0, Droite	               # V�rifie si la touche 'd' est press�e
	li a0 'z'
	beq t0, a0, Haut                        # V�rifie si la touche 'z' est press�e
	li a0 's'
	beq t0, a0, Bas                         # V�rifie si la touche 's' est press�e
	li a0 'q'
	beq t0, a0, Gauche                      # V�rifie si la touche 'q' est press�e
    
	suite_verif:
	# On dessine le serpent en vert � sa nouvelle coordonn�e
	lw a0 position_serpent
	lw t0 4(a0)
    
	loop_verif_clavier:			# parcours de la file jusqu'� la t�te du serpent
		addi a0 a0 4
		addi t0 t0 -1
		bnez t0 loop_verif_clavier 
    
	# On colorie le pixel de la nouvelle t�te en vert	
	lw a0 0(a0)				# a0 = pixel de la t�te
	jal I_adresseToCoord
	lw a2 greencolor 
	jal I_plot
    
	# �pilogue
	lw ra, 0(sp)
	lw t0, 4(sp)	
	addi sp, sp, 8
	ret

Droite:    
	# On commence par effacer le serpent de sa position actuelle
	jal effacer_serpent
    
	# On incr�mente de 4 l'adresse du serpent (ce qui fait qu'il se retrouve sur la case de droite)
	addi t6 t6 4	
	mv a1 t6	
	jal augmentation_taille		# On stocke sa nouvelle position            
	j suite_verif

Haut:  
	# On commence par effacer le serpent de sa position actuelle  
	jal effacer_serpent
	
	# On passe par les coorodnn�es pour le faire aller 1 case au dessus
	mv a0 t6 
	jal I_adresseToCoord
	addi a1 a1 -1
	jal I_coordToAdresse
	mv a1 a0
	jal augmentation_taille  	# On stocke sa nouvelle position  
	j suite_verif

Bas:   
	# On commence par effacer le serpent de sa position actuelle 
	jal effacer_serpent
	
	# On passe par les coorodnn�es pour le faire aller 1 case au dessus
	mv a0 t6
	jal I_adresseToCoord
	addi a1 a1 1
	jal I_coordToAdresse
	mv a1 a0
	jal augmentation_taille  	# On stocke sa nouvelle position	
	j suite_verif

Gauche:  
	# On commence par effacer le serpent de sa position actuelle  
	jal effacer_serpent
	
	# On d�cr�mente de 4 l'adresse du serpent (ce qui fait qu'il se retrouve sur la case de gauche)
	addi t6 t6 -4	
	mv a1 t6	
	jal augmentation_taille  	# On stocke sa nouvelle position   
	j suite_verif
    
effacer_serpent:	# Efface (colorie en noir) la position actuelle du serpent

	# prologue
	addi sp sp -20
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	
	# corps
	lw a3 position_serpent
	mv t2 a3
	lw t0 0(a3)	# t0 = l'indice de la t�te de la file
	mv t3 t0
	
	
	loop_effacer:			# parcours de la file jusqu'� la t�te
		addi a3 a3 4
		addi t0 t0 -1
		bnez t0 loop_effacer
		
	lw a0 0(a3)		# a0 = pixel de la t�te de la file
	jal I_adresseToCoord
	lw a2 blackcolor	
	jal I_plot		# On colorie le pixel en noir
	
	
	# si la t�te est d�j� � l'indice taille - 1 :
	lw t1 taille_serpent
	addi t1 t1 -1
	beq t3 t1 tete_en_fin_de_file
	
	#sinon:
	addi t3 t3 1		# on incr�mente l'indice de la t�te
	sw t3 0(t2)
	j end_defiler
	
	tete_en_fin_de_file:	# La nouvelle t�te se trouve au d�but de la file
		li t1 2
		sw t1 0(a0)
		j end_defiler
	
	end_defiler:	# �pilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra
	
    
I_coordToAdresse:
	# Sauvegarde les registres temporaires dans la pile
	addi sp, sp, -16
	sw ra, 0(sp)
	sw t0, 4(sp)
	sw t1, 8(sp)
	sw t3, 12(sp)

	# R�cup�rer les coordonn�es x et y
	mv t0, a0  # t0 = x
	mv t1, a1  # t1 = y

	# Charge la largeur de l'image Units (I_largeur)
	lw t3, I_largeur

	# Calcule l'adresse de l'entier associ� au pixel (Unit) � partir de x et y
	mul t1, t1, t3
	add t0, t0, t1  # t0 = x + y*I_largeur

	# Adresse de l'entier dans la m�moire image
	lw a0, firstAddress	# Adresse de d�but de la m�moire image
	slli t0, t0, 2  # Multiplier x + y*I_largeur par 4 (taille d'un entier en octets)
	add a0, a0, t0  # Adresse de la position dans la m�moire
	
	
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
	
	# t0 = adresse - Adresse de d�but de la m�moire image
	mv t0, a0
	lw t1, firstAddress 
	sub t0, t0, t1

	# t0 = (adresse - Adresse de d�but de la m�moire image) / 4 (taille d'un entier en octets)
	srli t0, t0, 2

	# Charge la largeur de l'image Units (I_largeur)
	lw t3, I_largeur

	# t1 = (adresse - Adresse de d�but de la m�moire image) % I_largeur (reste de la division)
	rem t1, t0, t3
	
	# t0 = (adresse - Adresse de début de la m�moire image) / I_largeur (quotient de la division)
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
   
	# Appel de la fonction I_coordToAdresse pour obtenir l'adresse de l'entier associ� au pixel
	jal I_coordToAdresse

	# L'adresse de l'entier dans la m�moire image est maintenant dans a0
	# Stocke la couleur � l'adresse calcul�e
	sw a2, 0(a0)

	lw ra, 0(sp)
	addi sp, sp, 4
	jr ra
	
	
afficherSerpent:
	# Sauvegarde des registres temporaires dans la pile
	addi sp sp -24
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	sw t6 20(sp)
	
	# corps
	lw a0 position_serpent
	mv t1 a0		# t1 = tableau a0 temporaire
	mv t6 a0		# t6 = tableau a0 temporaire (pour la deuxi�me partie du deuxi�me cas)
	lw t0 0(a0)		# t0 = l'indice de la t�te
	lw t2 4(a0)		# t2 = l'indice de la queue
	
	blt t2 t0 cas2_affiche	# Si la queue est avant la t�te, on passe au cas 2
	
	loop_lister_cas1:		# parcours de t1 juqu'� l'indice de la t�te
		addi t1 t1 4		
		addi t0 t0 -1
		bgtz t0 loop_lister_cas1
	
	lw t0 0(a0)
	loop_affiche_cas1:	# parcours de t1 de la t�te � la queue en coloriant le serpent		
		lw a0 0(t1)
		jal I_adresseToCoord
		lw a2 greencolor
		jal I_plot		
		addi t1 t1 4
		addi t2 t2 -1
		blt t0 t2 loop_affiche_cas1
	
	j end_lister
	
	cas2_affiche:
		loop_lister_cas2_tete:	# parcours de t1 juqu'� l'indice de la t�te
			addi t1 t1 4		
			addi t0 t0 -1
			bnez t0 loop_lister_cas2_tete
		
		lw t0 0(a0)		
		lw t2 taille_serpent
		loop_lister_cas2_tete_2:	# parcours de t1 de la t�te � la fin de la file en affichant l'�l�ment
			lw a0 0(t1)
			jal I_adresseToCoord
			lw a2 greencolor
			jal I_plot
			addi t1 t1 4
			addi t2 t2 -1
			bne t2 t0 loop_lister_cas2_tete_2
			
		lw  t0 4(t6)
		addi t6 t6 8
		li t3 2
		loop_lister_cas2_queue:		# parcours de t6 du d�but de la file � la queue en affichant l'�l�ment
			lw a0 0(t6)
			jal I_adresseToCoord
			lw a2 greencolor
			jal I_plot
			addi t6 t6 4
			addi t3 t3 1
			ble t3 t0 loop_lister_cas2_queue
			
		j end_lister
			
		
	end_lister: 	#epilogue
		
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		lw t3 20(sp)
		addi sp sp 24
		jr ra
	

	
F_contient:
# entr�es a0 une file et a1 un pixel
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
	
	blt t2 t0 cas2_contient	# si la queue est avant la t�te, on passe au cas 2
	
	# parcours de t1 de la t�te � la queue:
	loop_contient_1:			# parcours de t1 juqu'� l'indice de la t�te
		addi t1 t1 4		
		addi t0 t0 -1
		bnez t0 loop_contient_1
		
	lw t0 0(a0)
	addi t0 t0 -1				# t0 = indice de la t�te de la file - 1
	loop_contient_2:			# parcours de t1 jusqu'� l'indice de la queue
		lw t3 0(t1)
		beq t3 a1 contient_vrai_f		# test si la case actuelle � la valeur a1
		addi t1 t1 4
		addi t2 t2 -1
		bne t2 t0 loop_contient_2
	
	j contient_faux_f			
	
	cas2_contient:
		addi t1 t1 8
		addi t2 t2 -2
		loop_contient_cas2_queue:		# parcours de a0 juqu'� l'indice de la queue
			lw t3 0(t1)	
			beq t3 a1 contient_vrai_f		# test si la case actuelle � la valeur a1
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
		lw t2 taille_serpent
		loop_contient_cas2_tete_2:			# parcours de t1 juqu'� la fin de la file
			lw t3 0(t1)		
			beq t3 a1 contient_vrai_f		# test si la case actuelle � la valeur a1
			addi t1 t1 4
			addi t2 t2 -1
			bne t2 t0 loop_contient_cas2_tete_2
			
		j contient_faux_f			
	
	contient_vrai_f:
		li a0 1
		j end_contient_f
		
	contient_faux_f:
		li a0 0
		j end_contient_f
		
	end_contient_f:	# epilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra	

augmentation_taille:
# entr�e : a1 le pixel � ajouter
	# prologue
	addi sp sp -20
	sw ra 0(sp)
	sw t0 4(sp)
	sw t1 8(sp)
	sw t2 12(sp)
	sw t3 16(sp)
	
	# corps
	
	lw a0 position_serpent
	mv t1 a0		# t1 = tableau a0 temporaire
	
	# si l'indice de la queue est le dernier indice du tableau:
	lw t0 4(a0)		# t0 = indice de la queue
	lw t2 taille_serpent
	addi t2 t2 -1		# t2 = taille de la file - 1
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
	
			
	tableau_deja_rempli:	# Ce cas n'est pas pr�vu. Mais au cas o�, il n'a aucun effet.
		j end_enfiler
	
	end_enfiler:	# �pilogue
		lw ra 0(sp)
		lw t0 4(sp)
		lw t1 8(sp)
		lw t2 12(sp)
		lw t3 16(sp)
		addi sp sp 20
		jr ra


FinSerpent:
	la a0, message_fin	              
	li a7, 4                                 
	ecall		# Appel syst�me pour afficher un message
    
	li a7, 10
	ecall		# Appel syst�me pour finir l'ex�cution 
