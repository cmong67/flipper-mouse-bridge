#include <assert.h>
#include "../Flipper/radar_layout.h"
int main(void) {
    RadarSize wide=radar_size(1920,1080);
    assert(wide.width==56 && wide.height==32);
    const int dims[][2]={{0,0},{1920,1080},{1080,1920},{5120,1440},{1024,768},{1,32768},{32768,1}};
    for(unsigned i=0;i<sizeof(dims)/sizeof(*dims);i++) {
        RadarSize r=radar_size(dims[i][0],dims[i][1]);
        int x=86-r.width/2,y=29-r.height/2;
        assert(x>=47 && x+r.width<=126 && y>=13 && y+r.height<=45);
        assert(r.width>=1 && r.height>=1);
    }
}
