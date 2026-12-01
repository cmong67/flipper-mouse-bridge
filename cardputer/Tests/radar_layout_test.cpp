#include "../Firmware/src/radar_layout.h"
#include <cassert>
#include <iostream>
int main() {
 for(auto w:{1,800,1080,1920,2560,3440,32768}) for(auto h:{1,768,1080,1440,2160,32768}) {
  const auto r=fitRadar(w,h);
  assert(r.width>=1 && r.height>=1);
  assert(r.left>=112 && r.left+r.width<=196);
  assert(r.top>=35 && r.top+r.height<=85);
  assert(r.left<=RadarLayout::centerX && RadarLayout::centerX<r.left+r.width);
  assert(r.top<=RadarLayout::centerY && RadarLayout::centerY<r.top+r.height);
 }
 auto r=fitRadar(2560,1440); assert(r.width==84 && r.height==47);
 auto p=fitRadar(1080,1920); assert(p.width==28 && p.height==50);
 auto u=fitRadar(3440,1440); assert(u.width==84 && u.height==35);
 assert(fitRadar(0,0).height==47);
 std::cout<<"PASS: 84x47 at 16:9 vs 32x18 previously; bounds safe for portrait, ultrawide and extreme inputs" << std::endl;
}
