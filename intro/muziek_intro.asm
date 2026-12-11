// muziek_intro.asm — gemaakt door intro.py: muziek.asm (muziek.py) op $5000
*=$5000 "Muziek"
#import "muziek.asm"
.errorif (* > $d000), "de muziek is te lang (tot $cfff): kies een korter stuk met --tot"
