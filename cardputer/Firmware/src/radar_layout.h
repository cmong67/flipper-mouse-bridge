#pragma once
struct RadarLayout {
 static constexpr int centerX=154,centerY=60,maxWidth=84,maxHeight=50;
};
struct RadarRect {int left,top,width,height;};
inline RadarRect fitRadar(int w,int h) {
 using L=RadarLayout;
 if(w<1 || h<1) {w=1920;h=1080;}
 int width=L::maxWidth,height=L::maxHeight;
 if(w*height>=h*width) {height=h*width/w;if(height<1)height=1;}
 else {width=w*height/h;if(width<1)width=1;}
 return {L::centerX-width/2,L::centerY-height/2,width,height};
}
