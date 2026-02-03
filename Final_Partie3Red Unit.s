.data
firstAddress:  .word 0x10010000  	# Adresse de départ de la section de mémoire
endAddress:    .word 0x10011000  	# Adresse de fin de la section de mémoire --> afin de définir  la fin de la plage mémoire que je souhaite remplir avec la couleur rouge
redcolor:       .word 0x00ff0000  	# Couleur rouge (0x00ff0000)

.text
    
    lw t0, firstAddress  # Chargement de l'adresse de départ dans le registre t0

    lw t1, endAddress	 # Chargement de l'adresse de fin dans le registre t1
    
    lw t2, redcolor	# Chargement de la couleur (rouge) dans le registre t2

memo:
   
    sw t2, 0(t0)	 # Ecrit la couleur dans la mémoire à l'adresse pointée par t0

    addi t0, t0, 4      # Incrémente l'adresse de mémoire  --> avancement de 4 octets
# (Et si à la place de 4 on avançait de 8 octet cela provoquerait un remplissage irrégulier de la mémoire car les données sont organisées en 4 octets.)

    bne t0, t1, memo	# Compare t0 avec t1 pour vérifier si  la fin de la section est atteinte

    j exit	#si la comparaison est TRUE on bascule dans exit

exit:
  
    li a7, 10 
    ecall	#l'appel système de sortie du programme
