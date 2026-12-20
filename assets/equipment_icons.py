"""Draw each of the 100 equipment icons on a 48-pixel grid."""

from pathlib import Path
from PIL import Image, ImageDraw, ImageOps


PALETTES = [
    ("#a34f50","#efb481"), ("#44657f","#a5cfdf"), ("#927749","#e7c88c"),
    ("#32685e","#9bd1ad"), ("#826179","#e0b1ce"), ("#9b593c","#ffc28f"),
    ("#4e6b55","#c6d18e"), ("#545367","#bfb5d2"), ("#865153","#e5b9b0"),
    ("#725286","#e0bfec"),
]


def equipment_icon(item_id):
    slot, variant = item_id % 10, item_id // 10
    image = Image.new("RGB", (48, 48), "#241b21")
    draw = ImageDraw.Draw(image)
    main, light = PALETTES[(slot * 3 + variant) % 10]
    edge = "#100d16"
    draw.rounded_rectangle((0,0,47,47),4,outline="#59444a")

    def polygon(points, fill=main):
        draw.polygon(points, fill=fill, outline=edge, width=2)

    def box(bounds, fill=main):
        draw.rectangle(bounds, fill=fill, outline=edge, width=2)

    def oval(bounds, fill=main):
        draw.ellipse(bounds, fill=fill, outline=edge, width=2)

    def stitch(points, width=2):
        draw.line(points, fill=light, width=width)

    if item_id == 10:
        coat = Image.open(Path(__file__).resolve().parent.parent / "godot/assets/coat.webp").convert("RGBA")
        coat = ImageOps.contain(coat,(43,43))
        image.paste(coat,((48-coat.width)//2,(48-coat.height)//2),coat)
    elif slot == 0:
        sleeve = [18,0,32,10,20,34,31,27,20,36][variant]
        hem = 36 + variant % 3 * 2
        polygon([(16,10),(22,7),(26,7),(32,10),(42,sleeve),(38,sleeve+5),(33,19),(33,hem),(15,hem),(15,19),(10,sleeve+5),(6,sleeve)])
        stitch([(20,9),(24,15),(28,9),(24,23),(24,hem-3)])
        for y in range(25,hem-2,5):
            stitch([(25,y),(27,y)])
    elif slot == 1:
        hem = [28,34,36,40,39,40,37,39,43,43][variant]
        if variant in (1,8,9):
            polygon([(15,11),(33,11),(39,hem),(9,hem)])
            for x in (17,24,31):
                stitch([(24+(x-24)//2,15),(x,hem-4)])
        else:
            polygon([(12,12),(36,12),(34,hem),(26,hem),(24,25),(22,hem),(13,hem)])
            stitch([(14,17),(34,17),(31,22)])
            stitch([(17,hem-4),(17,23),(21,20)])
    elif slot == 2:
        if variant in (2,3,7):
            oval((5,26,43,37))
        if variant in (0,3,5):
            polygon([(22,25),(42,27),(41,33),(22,33)])
        if variant == 9:
            polygon([(7,14),(14,23),(20,12),(24,22),(31,11),(35,24),(41,16),(38,35),(10,35)])
        elif variant == 8:
            oval((10,13,36,37),edge)
            for x,y in ((11,19),(17,12),(25,11),(32,15)):
                oval((x,y,x+8,y+8),light)
        else:
            polygon([(9,28),(12,17),(17,12-variant%3),(29,10+variant%4),(36,17),(37,31),(13,33)])
            stitch([(13,26),(35,25)])
            if variant in (1,6):
                oval((20,5,29,14),light)
    elif slot == 3:
        if variant in (3,5,7,8,9):
            draw.arc((10,7,38,34),0,360,fill=light,width=3)
            if variant in (8,9):
                polygon([(24,22),(27,29),(34,31),(29,35),(30,42),(24,38),(18,42),(19,35),(14,31),(21,29)],light)
            else:
                box((19,27,29,39))
                stitch([(21,30),(27,30)])
        elif variant in (1,2):
            polygon([(11,10),(24,17),(37,10),(32,27),(24,22),(16,27)])
            if variant == 1:
                polygon([(23,18),(27,20),(29,36),(24,42),(19,36)])
        else:
            draw.arc((7,11,41,33),0,355,fill=main,width=8)
            polygon([(28,20),(37,22),(36,40),(30,38)])
            stitch([(12,28),(19,31),(28,29),(31,37)])
    elif slot == 4:
        if variant == 3:
            polygon([(11,34),(10,25),(15,28),(14,12),(19,10),(21,21),(23,8),(28,9),(29,21),(32,13),(36,15),(37,28),(32,40),(17,41)])
            stitch([(18,35),(32,35)])
        elif variant in (0,1,7,8,9):
            polygon([(9,37),(12,41),(36,15),(38,8),(31,11)])
            stitch([(14,35),(33,14)],3)
            if variant >= 7:
                polygon([(30,10),(34,5),(42,9),(36,16)],light)
        elif variant in (2,4):
            polygon([(12,37),(17,41),(31,18),(26,14)])
            polygon([(19,13),(24,7),(39,14),(35,22)])
            stitch([(24,10),(35,15)])
        elif variant == 5:
            oval((7,25,24,42))
            oval((24,24,41,41))
            stitch([(15,29),(32,8),(24,33),(16,10)],3)
        else:
            draw.arc((5,6,42,38),180,360,fill=light,width=5)
            polygon([(6,22),(12,14),(23,9),(35,14),(41,22),(23,19)])
            stitch([(23,20),(23,39),(32,41),(34,36)])
    elif slot == 5:
        if variant in (2,4,5,8):
            box((20,5,28,43))
            if variant == 5:
                box((13,15,35,33))
            else:
                oval((13,13,35,35))
            stitch([(24,18),(24,24),(29,27)])
            if variant == 8:
                stitch([(15,25),(19,17),(28,17),(33,24)])
        else:
            if variant in (1,7):
                draw.rounded_rectangle((7,13,41,34),6,outline=main,width=5)
            else:
                draw.ellipse((7,12,41,36),outline=main,width=6)
            for x,y in ((10,19),(15,13),(24,12),(34,15),(38,22),(33,32),(23,36),(13,31)):
                if variant in (0,3) or (x+variant)%3 == 0:
                    oval((x-3,y-3,x+3,y+3),light)
            if variant in (6,9):
                polygon([(21,28),(24,25),(27,28),(24,34)],light)
    elif slot == 6:
        y=19+variant%3
        polygon([(5,y),(40,y-3),(43,y+6),(5,y+10)])
        if variant in (2,4,8,9):
            oval((16,y-3,30,y+10),light)
            oval((20,y,26,y+6),edge)
        else:
            box((16,y-3,31,y+11),light)
            box((20,y,28,y+7),edge)
        for x in (7,11,35,39):
            stitch([(x,y+3),(x,y+5)])
        if variant in (3,6):
            box((32,y+4,42,y+16))
        if variant in (1,4,8):
            polygon([(24,y+5),(30,y+8),(35,y+17),(29,y+17)],light)
        if variant == 5:
            box((34,y-4,43,y+4),light)
    elif slot == 7:
        boot = [19,27,8,13,21,14,30,29,25,6][variant]
        length = [42,38,41,44,44,42,43,44,39,40][variant]
        polygon([(12,boot),(25,boot),(27,max(25,boot)),(34,29),(length,32),(length,39),(8,39),(7,33),(12,max(26,boot))])
        stitch([(9,35),(40,35)],3)
        if variant in (0,3,4,5,9):
            for z in range(3):
                stitch([(15+z*3,23+z*2),(22+z*3,21+z*2)])
        else:
            stitch([(14,24),(27,28),(32,31)])
        if variant == 6:
            stitch([(11,30),(17,21),(25,26),(35,33)],3)
        elif variant == 8:
            for x,y in ((21,29),(23,26),(25,29),(23,32)):
                oval((x-2,y-2,x+2,y+2),light)
        elif variant == 2:
            stitch([(15,12),(23,12),(23,22)],4)
    elif slot == 8:
        draw.arc((13,5,34,27),180,360,fill=light,width=4)
        if variant in (0,3,5):
            polygon([(11,38),(10,21),(17,12),(31,12),(38,21),(37,40)])
        elif variant in (4,7,8):
            box((6,17,42,40))
        else:
            polygon([(8,15),(40,15),(35,39),(14,39)])
        if variant in (0,2,3):
            box((15,26,33,36),light)
            if variant == 3:
                stitch([(14,22),(20,18),(28,18),(34,22)])
        elif variant == 9:
            polygon([(15,14),(24,20),(35,14),(37,35),(30,41),(18,41),(9,35)])
            stitch([(18,15),(24,19),(31,15)])
        elif variant == 8:
            for x in (12,18,24,30,36):
                stitch([(x,23),(x,35)],1)
        elif variant == 7:
            for x in (13,21,29,37):
                stitch([(x,19),(x,37)],1)
        else:
            stitch([(10,22),(38,22),(32,28),(17,28)])
    else:
        if variant == 0:
            oval((8,9,24,25),light)
            oval((12,13,20,21),edge)
            box((21,18,39,23),light)
            box((31,23,36,29),light)
        elif variant == 5:
            oval((8,8,40,40))
            polygon([(24,13),(29,28),(16,32)],light)
        elif variant == 9:
            polygon([(15,8),(33,8),(30,19),(25,23),(30,28),(33,40),(15,40),(18,28),(23,23),(18,19)])
            stitch([(19,35),(24,29),(29,35)])
        elif variant in (1,6,8):
            box((6,15,42,34))
            box((10,19,20,29),light)
            stitch([(23,21),(37,21),(37,26),(24,26)])
        else:
            polygon([(10,11),(34,10),(38,35),(13,38)])
            stitch([(15,17),(30,15),(32,20),(17,22)],2)
            stitch([(17,28),(33,26)])
    return image.resize((96,96),Image.Resampling.NEAREST)
