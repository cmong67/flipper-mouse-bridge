#pragma once

typedef struct {int width, height;} RadarSize;

static inline RadarSize radar_size(int width,int height) {
    RadarSize r={78,32};
    if(width>0 && height>0 && width<=32768 && height<=32768) {
        if(width*32 > height*78) r.height=78*height/width;
        else r.width=32*width/height;
    }
    if(r.width<1) r.width=1;
    if(r.height<1) r.height=1;
    return r;
}
