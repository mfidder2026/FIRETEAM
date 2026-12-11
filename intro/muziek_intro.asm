// muziek_intro.asm — gemaakt door intro.py: muziek.asm (muziek.py) op $5000. muziek.asm komt nu van bouw.sh
// (muziek/parade.mid).
*=$5000 "Muziek"
#import "muziek.asm"
.errorif (* > $d000), "de muziek is te lang (tot $cfff): kies een korter stuk met --tot"
.errorif (* > $5800), "FIRETEAM: de muziek loopt in de schermen van de helikopterscène ($5800)"
