import sys
from pathlib import Path
import re
import unittest

def luminance(s):
    rgb=[int(s[i:i+2],16)/255 for i in (1,3,5)]
    return sum(w*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),rgb))

class Contrast(unittest.TestCase):
    def test_taskbar(self):
        ice=Path(sys.argv[1])
        theme=re.search(r'Theme="([^"]+)"',(ice/'theme').read_text())[1]
        values={}
        for p in (ice/'themes'/theme,ice/'preferences',ice/'prefoverride'):
            if p.exists():
                values.update(re.findall(r'^\s*(\w+)\s*=\s*"?(#[0-9a-fA-F]{6})"?\s*$',p.read_text(),re.M))
        for state in ('Normal','Active','Minimized'):
            bg=luminance(values['Color'+state+'TaskBarApp'])
            fg=luminance(values['Color'+state+'TaskBarAppText'])
            self.assertGreaterEqual((max(bg,fg)+.05)/(min(bg,fg)+.05),4.5,state)

if __name__=='__main__':
    unittest.main(argv=[sys.argv[0]])
