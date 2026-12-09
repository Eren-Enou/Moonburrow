"""Measured source-value study; these panels are textures, not portrait recipes."""
from pathlib import Path
import json
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
import build_experiments as art
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageOps

def ramp(value,c):
    v=value[:,:,None]
    low=c*np.array([.32,.28,.42]);high=c*.4+.6
    return np.where(v<.5,low+(c-low)*v*2,c+(high-c)*(v-.5)*2)

def main():
    c=np.array([188,128,99])/255;w=np.array([.299,.587,.114])
    sheet=Image.new('RGB',(1800,1300),'#201c2c');d=ImageDraw.Draw(sheet)
    def font(n):
        p=Path('C:/Windows/Fonts/segoeui.ttf')
        return ImageFont.truetype(str(p),n) if p.exists() else ImageFont.load_default(size=n)
    def text(x,y,s,n=22):d.text((x,y),s,font=font(n),fill='#e9dfd0')
    text(30,20,'B2 / source value calibration / texture inputs, not assembled portraits',30)
    records=[]
    for i in range(2):
        id=f'identity0{i+1}';im=art.source(id);value=art.lum(im)
        roi=(art.XX>350)&(art.XX<675)&(art.YY>430)&(art.YY<850)
        median=float(np.median(value[roi]))
        plain=art.tone(im,median);inverse=art.skin_tone(im)
        selected=(art.ellipse(365,625,40,65)>.9)|(art.ellipse(650,625,40,65)>.9)|((art.XX>440)&(art.XX<580)&(art.YY>350)&(art.YY<430))
        old_luma=ramp(art.lum(plain),c)@w
        new_luma=ramp(art.lum(inverse),c)@w
        palettes={}
        for name,hex in [('light','e4b998'),('medium','bc8063'),('dark','654233')]:
            color=np.array([int(hex[k:k+2],16)/255 for k in [0,2,4]])
            pixels=ramp(art.lum(inverse),color)
            palettes[name]={'output_luminance_quantiles':np.quantile((pixels@w)[selected],[.05,.5,.95]).tolist(),
                            'note':'Only medium is calibrated to source value; other tones intentionally recolor.'}
        record={'identity':id,'source_sha256':art.sha(art.ASSET/'templates'/(id+'_source.png')),
          'source_luminance_quantiles':np.quantile(value[selected],[.05,.5,.95]).tolist(),
          'median_normalized_reference_luma_mae':float(np.mean(np.abs(old_luma[selected]-value[selected]))),
          'inverse_encoded_reference_luma_mae':float(np.mean(np.abs(new_luma[selected]-value[selected]))),
          'palettes':palettes}
        records.append(record)
        y=108+i*565
        for j,(label,panel)in enumerate([('Native authored color',im),('Raw grayscale',ImageOps.grayscale(im).convert('RGBA')),
                                        ('Median-normalized gray',plain),('Inverse-ramp gray',inverse)]):
            x=30+j*442;text(x,y,label,23)
            crop=panel.crop((315,430,710,875)).convert('RGBA')
            crop=ImageOps.contain(crop,(410,430),Image.Resampling.LANCZOS)
            sheet.paste(crop,(x,y+45),crop)
        text(30,y+495,id+' / medium-reference luminance MAE: median %.4f; inverse %.4f' %
             (record['median_normalized_reference_luma_mae'],record['inverse_encoded_reference_luma_mae']),22)
    text(30,1250,'Measured on cheek/forehead source zones. This is source-value fidelity, not an artistic score or GPU verification.',20)
    sheet.save(HERE/'value-calibration.png')
    art.dump(HERE/'value-measurements.json',{'reference_rgb':[188,128,99],'analysis':'shader/CPU piecewise luminance, sRGB-byte-domain like shared CPU compositor',
      'zones':'cheek ellipses(365,625,40,65)/(650,625,40,65); forehead x440..580,y350..430',
      'shader':'scripts/ui/portrait_tint.gdshader; unchanged','records':records,
      'caveats':['No native-color equivalence for arbitrary palettes','No restoration of lost independent chroma by grayscale',
                 'No GPU color-space/physical-device proof','No claim that low pixel error means beautiful anatomy']})
    print(json.dumps(records,indent=2))

if __name__=='__main__':main()
