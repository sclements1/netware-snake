#include "nw_geometry.h"
#include <math.h>
void nw_grid_for_view(double width,double height,int faithful,int wide,int size,int *columns,int *rows) {
    if (!columns || !rows)return;
    if (faithful) {*columns=80;*rows=25;return;}
    const int selected_rows=size==0?34:size==2?18:25;
    int selected_columns=80;
    if (wide && width>0 && height>0) {
        selected_columns=(int)floor((width/height)*(double)selected_rows*2.0);
        if (selected_columns<80)selected_columns=80;
        if (selected_columns>512)selected_columns=512;
    }
    *columns=selected_columns;*rows=selected_rows;
}
void nw_grid_for_active_vga(int size,int *columns,int *rows) {
    const int cols[]={112,80,64},lines[]={42,30,24};
    if(size<0||size>2)size=1;
    if(columns)*columns=cols[size];
    if(rows)*rows=lines[size];
}
void nw_grid_metrics(double width,double height,int cols,int rows,double *cellw,double *cellh,double *x,double *y) {
    if (width<=0 || height<=0 || cols<=0 || rows<=0) {
        if(cellw)*cellw=0;
        if(cellh)*cellh=0;
        if(x)*x=0;
        if(y)*y=0;
        return;
    }
    const double h=fmin(height/(double)rows, 2.0*width/(double)cols);
    const double w=h*0.5;
    if(cellw)*cellw=w;
    if(cellh)*cellh=h;
    if(x)*x=(width-w*(double)cols)/2.0;
    if(y)*y=(height-h*(double)rows)/2.0;
}

void nw_grid_metrics_for_mode(double width,double height,int cols,int rows,int faithful,
                              double *cellw,double *cellh,double *x,double *y) {
    if (!faithful) {
        nw_grid_metrics(width,height,cols,rows,cellw,cellh,x,y);
        return;
    }
    if (width<=0 || height<=0 || cols<=0 || rows<=0) {
        if(cellw)*cellw=0;
        if(cellh)*cellh=0;
        if(x)*x=0;
        if(y)*y=0;
        return;
    }
    /* Model a 640x480 VGA picture inside any display size. The historical
       80x25 glyph raster is 80*8 by 25*16 = 640x400, so it sits centered
       within the VGA viewport with 40 virtual scanlines of black at top
       and bottom. This intentionally favors a consistent 4:3 presentation
       over extending or stretching the snake into physical widescreen. */
    const double scale=fmin(width/640.0,height/480.0);
    const double viewport_x=(width-640.0*scale)*0.5;
    const double viewport_y=(height-480.0*scale)*0.5;
    if(cellw)*cellw=(640.0*scale)/(double)cols;
    if(cellh)*cellh=(400.0*scale)/(double)rows;
    if(x)*x=viewport_x;
    if(y)*y=viewport_y+40.0*scale;
}

void nw_grid_for_full_screen(double width,double height,int size,int *columns,int *rows,
                            double *cellw,double *cellh,double *x,double *y) {
    int cols=0,lines=0;double cw=0,ch=0,ox=0,oy=0;
    if(isfinite(width)&&isfinite(height)&&width>0&&height>0) {
        double low=fmax(2.0*width/4096.0,height/2048.0);
        double high=fmin(2.0*width/40.0,height/14.0);
        if(isfinite(low)&&isfinite(high)&&low>0&&high>=low) {
            ch=fmax(low,fmin(high,height/(size==0?34.0:size==2?18.0:25.0)));cw=ch*.5;
            cols=(int)ceil(width/cw-1e-9);lines=(int)ceil(height/ch-1e-9);
            ox=(width-cols*cw)*.5;oy=(height-lines*ch)*.5;
        }
    }
    if(columns)*columns=cols;if(rows)*rows=lines;
    if(cellw)*cellw=cw;if(cellh)*cellh=ch;if(x)*x=ox;if(y)*y=oy;
}
