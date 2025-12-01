#include <math.h>
#include <iostream>
#include <string>

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <windows.h>

#include <tchar.h>

#include <strsafe.h>


const char* outputstart = "P3\n8000 8000\n255\n";
const unsigned long long int pixs = 8000;

//cudaError_t addWithCuda(int *c, const int *a, const int *b, unsigned int size);

/*
class complexn {
public:
    double real = 0, img = 0;
    complexn()
    {
    };

    complexn(double a, double b)
    {
        real = a;
        img = b;
    };
    double Real();
    double Img();
    void Real(double c);
    void Img(double c);
 //   string print();

};
double complexn::Real() { return(real); };
double complexn::Img() { return(img); };
void complexn::Real(double a) { real = a; };
void complexn::Img(double a) { img = a; };
/*
string complexn::print() {
    string r = to_string(real);
    string out = r + " + " + to_string(img) + "*i";
    return(out);
};


 complexn multiply(complexn a, complexn b) {
    complexn out(0, 0);
    out.Real(a.Real() * b.Real() - (a.Img() * b.Img()));
    out.Img(a.Real() * b.Img() + b.Real() * a.Img());
    return(out);
};

complexn scale(complexn a, double b) {
    complexn  out(0, 0);
    out.Real(a.Real() * b);
    out.Img(a.Img() * b);
    return(out);
};

complexn add(complexn a, complexn b) {
    complexn out(0, 0);
    out.Real(a.Real() + b.Real());
    out.Img(a.Img() + b.Img());
    return(out);
};

complexn subt(complexn a, complexn b) {
    complexn out(0, 0);
    out.Real(a.Real() - b.Real());
    out.Img(a.Img() - b.Img());
    return(out);
};

complexn conj(complexn a) {
    complexn out(a.Real(), -(a.Img()));
    return(out);
};

complexn div(complexn a, complexn b) {
    complexn numr = multiply(a, conj(b));
    double denm = pow(b.Real(), 2) + pow(b.Img(), 2);
    complexn out(numr.Real() / denm, numr.Img() / denm);
    return(out);
};

double modulus(complexn a) {
    double out;
    out = sqrt(pow(a.Real(), 2) + pow(a.Img(), 2));
    return (out);
};


//const char *colors[20] = { {"255 204 229"},{"204 204 255"},{"204 255 255"},{"204 255 204"},{"255 255 204"},{"255 153 204"},{"204 153 255"},{"153 153 255"},{"204 255 153"},{"255 102 102"},{"255 255 102"},{"51 51 255"},{"51 255 51"},{"255 255 51"},{"255 51 51"},{"255 0 127"},{"0 102 204"},{"0 204 102"},{"102 204 0"},{"204 102 0"} };


 //x^6-1
 complexn poly10(complexn in)
 {
     complexn out = multiply(in, in);
     out = multiply(out, out);
     out = multiply(out, multiply(in, in));
     complexn a(-1, 0);
     out = add(out, a);
     return(out);
 };

 //6x^5
 complexn poly11(complexn in)
 {
     complexn out = multiply(in, in);
     out = multiply(out, out);
     out = multiply(out, in);
     out = scale(out, 6);
     return(out);
 };
 */
 //const complexn root1(-1, 0), root2(1, 0), root3(-.5, -.866025), root4(.5, .866025), root5(.5, -.866025), root6(-.5, .866025);
 //const complexn roots5[6] = { root1,root2,root3,root4,root5,root6 };



__device__ void sum(double a[2], double b[2], double out[2])
{
    out[0] = a[0] + b[0];
    out[1] = a[1] + b[1];
}
__device__ void subt(double a[2], double b[2], double out[2])
{
    out[0] = a[0] - b[0];
    out[1] = a[1] - b[1];
}
__device__ void mult(double a[2], double b[2], double out[2])
{
    out[0] = a[0] * b[0] - a[1] * b[1];
    out[1] = a[0] * b[1] + a[1] * b[0];
}
__device__ void conj(double a[2], double out[2])
{
    out[0] = a[0];
    out[1] = -a[1];
}
__device__ void div(double a[2], double b[2], double out[2])
{
    double con[2];
    double step[2];
    conj(b, con);
    mult(a, con, step);
    double denm = pow(b[0], 2) + pow(b[1], 2);
    out[0] = step[0] / denm;
    out[1] = step[1] / denm;
}
__device__ void scale(double a[2], double b, double out[2])
{
    out[0] = b * a[0];
    out[1] = b * a[1];
}
__device__ void mody(double a[2], double out[1])
{
    out[0] = sqrt(pow(a[0], 2) + pow(a[1], 2));
}
//x^6-1
__device__ void poly10(double a[2], double out[2])
{
    double mid[2];
    double mid2[2];
    mult(a, a, mid2);
    mult(mid2, mid2, mid);
    mult(mid, mid2, out);
    out[0] = out[0] - 1;
}
//6x^5
__device__ void poly11(double a[2], double out[2])
{
    double mid[2];
    mult(a, a, mid);
    mult(mid, mid, out);
    mult(out, a, mid);
    scale(mid, 6, out);
}
//x^12-x^6+1
__device__ void poly12(double a[2], double out[2])
{
    double mid[2];
    double mid2[2];

    mult(a, a, out); //x^2
    mult(out, out, mid); //x^4
    mult(out, mid, mid2);//x^6
    mult(mid2, mid2, out); //x^12
    subt(out, mid2, out);
    out[0] = out[0] + 1;
}
//12x^11-6x^5
__device__ void poly13(double a[2], double out[2])
{
    double mid[2];
    double mid2[2];
    mult(a, a, mid);
    mult(mid, mid, mid2);
    mult(mid2, a, mid);
    mult(mid, mid, mid2);
    mult(mid2, a, out);
    scale(mid, 6, mid);
    scale(out, 12, out);
    subt(out, mid, out);
}
//(x^6-1)(x^12-x^6+1)
__device__ void poly14(double a[2], double out[2])
{
    double mid[2];
    double mid2[2];
    poly10(a, mid);
    poly12(a, mid2);
    mult(mid, mid2, out);
}
//(6x^5)(12x^11+6x^5)
__device__ void poly15(double a[2], double out[2])
{
    double mid[2];
    double mid2[2];
    double mid3[2];
    poly10(a, mid);
    poly13(a, mid2);
    mult(mid, mid2, out);
    poly12(a, mid);
    poly11(a, mid2);
    mult(mid, mid2, mid3);
    sum(out, mid3, out);
}


__global__ void fractalLine(int* picks)
{
    double roots3[18][2] = { { -1,0},{1,0},{ -.5,-.866025},{.5,.866025},{.5,-.866025},{ -.5,.866025 }, {-.984808,-.173648},{.984808,.173648},{-.642788,-.766044},{.642788,.766044},{-.34202,-.939693},{.34202,.939693},{.34202,-.939693},{-.34202,.939693},{.642788,-.766044},{-.642788,.766044},{.984808,-.173648},{-.984808,.173648} };
    double roots5[6][2] = { { -1,0},{1,0},{ -.5,-.866025},{.5,.866025},{.5,-.866025},{ -.5,.866025 } };
    double roots2[12][2] = { {-.984808,-.173648},{.984808,.173648},{-.642788,-.766044},{.642788,.766044},{-.34202,-.939693},{.34202,.939693},{.34202,-.939693},{-.34202,.939693},{.642788,-.766044},{-.642788,.766044},{.984808,-.173648},{-.984808,.173648} };
    //    int colors[20][3] = { {255, 204, 229},{204, 204, 255},{204, 255, 255},{204, 255, 204},{255, 255, 204},{255, 153, 204},{204, 153, 255},{153, 153, 255},{204, 255, 153},{255, 102, 102},{255, 255, 102},{051, 051, 255},{051, 255, 051},{255, 255, 051},{255, 051, 051},{255, 000, 127},{000, 102, 204},{000, 204, 102},{102, 204, 000},{204, 102, 000} };
    //    char colors[20 * 12+1] = "255 204 229 204 204 255 204 255 255 204 255 204 255 255 204 255 153 204 204 153 255 153 153 255 204 255 153 255 102 102 255 255 102 051 051 255 051 255 051 255 255 051 255 051 051 255 000 127 000 102 204 000 204 102 102 204 000 204 102 000";

    int len = 6;
    double b[2] = { 2,2 };
    double a[2] = { -2,-2 };
    double temp[2];
    double temp2[2];
    double temp3[2];
    double mtemp[1] = { 0 };
    double w = abs(a[0] - b[0]);
    double bts = w / pixs;
    bool flag = 0;
    int    threadsPerBlock = blockDim.x * blockDim.y;
    int    threadNumInBlock = threadIdx.x + blockDim.x * threadIdx.y;
    int     blockNumInGrid = blockIdx.x + gridDim.x * blockIdx.y;
    int globalThreadNum = blockNumInGrid * threadsPerBlock + threadNumInBlock;
    int i = globalThreadNum;
    double o = 0;
    //    i = threadIdx.x;
        //itoa(i,line[0],10);
    double c[2] = { 0,0 };
    //   c[0] = a[0] + bts / 1;
    //   c[1] = a[1] + (bts / 2) + (i * bts);
    for (int ii = 0; ii < pixs; ii++)
    {
        c[0] = a[0] + (bts / 2) + (bts * ii);
        c[1] = a[1] + (bts / 2) + (i * bts);
        for (int iii = 0; iii < 200; iii++)
        {
            poly10(c, temp);
            poly11(c, temp2);
            div(temp, temp2, temp3);
            subt(c, temp3, b);
            c[0] = b[0];
            c[1] = b[1];
        }
        for (int iii = 0; iii < len; iii++)
        {
            subt(c, roots5[iii], temp);
            mody(temp, mtemp);
            if (mtemp[0] <= .00001)
            {
                picks[i * pixs + ii] = iii;
                flag = true;
                break;
            }
        }
        if (!flag) {
            picks[i * pixs + ii] = 19;
        }
        flag = false;

    }

}
// Helper function for using CUDA to add vectors in parallel.
cudaError_t please(int* c)
{
    int* dev_c = 0;
    cudaError_t cudaStatus;

    // Choose which GPU to run on, change this on a multi-GPU system.
    cudaStatus = cudaSetDevice(0);
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "cudaSetDevice failed!  Do you have a CUDA-capable GPU installed?");
        goto Error;
    }

    // Allocate GPU buffers for three vectors (two input, one output)    .
    cudaStatus = cudaMalloc((void**)&dev_c, pixs * pixs * sizeof(int));
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "cudaMalloc failed!");
        goto Error;
    }



    // Launch a kernel on the GPU with one thread for each element.
    fractalLine << <32, pixs / 32 >> > (dev_c);

    // Check for any errors launching the kernel
    cudaStatus = cudaGetLastError();
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "addKernel launch failed: %s\n", cudaGetErrorString(cudaStatus));
        goto Error;
    }

    // cudaDeviceSynchronize waits for the kernel to finish, and returns
    // any errors encountered during the launch.
    cudaStatus = cudaDeviceSynchronize();
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "cudaDeviceSynchronize returned error code %d after launching addKernel!\n", cudaStatus);
        goto Error;
    }

    // Copy output vector from GPU buffer to host memory.
    cudaStatus = cudaMemcpy(c, dev_c, pixs * pixs * sizeof(int), cudaMemcpyDeviceToHost);
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "cudaMemcpy failed!");
        goto Error;
    }

Error:
    cudaFree(dev_c);

    return cudaStatus;

}

/*
__global__ void addKernel(int *c, const int *a, const int *b)
{
    int i = threadIdx.x;
    c[i] = a[i] + b[i];
}
*/

int main()
{

    //   int* d_colors[20*3];
    //   complexn* d_roots;
    //   complexn aa[1], bb[1], * d_a, * d_b, a, b;
   /*
       a.Real(-2);
       a.Img(-2);
       b.Real(2);
       b.Img(2);
       */
    const int width = pixs;
    //    double w = abs(a.Real() - b.Real());
     //   double bt[1], * bits = (double*)malloc(sizeof(double));
     //   bt[0] = w / width;
     //   double *d_bits;
    int* picks = new int[width * width];


    //   bits = &bt;
    //    char* lines2 = new char[pixs * pixs * 12+1];
    //    int *lines=new int[pixs * pixs * 3];
    //    int *d_lines=new int[pixs*pixs*3];
    //    char* d_lines2 = new char[pixs * pixs * 12+1];
     //   double d_roots[6*2];

        //= cudaMalloc((void**)&d_lines, sizeof(int) * pixs * pixs * 3);
    //    status = cudaMalloc((void**)&d_lines2, sizeof(int) *( pixs * pixs * 12+1));

     //   status = cudaMalloc((void**)&d_colors, 480);
     //   status = cudaMalloc((void**)&d_roots, 96);
     //   cudaMemcpy(d_lines2,lines2,sizeof(char)*(pixs*pixs*12+1),cudaMemcpyHostToDevice);

    //    cudaMemcpy(d_lines,lines, sizeof(int)*pixs*pixs*3, cudaMemcpyHostToDevice);
     //   cudaMemcpy(d_colors, colors, 480, cudaMemcpyHostToDevice);
     //   cudaMemcpy(d_roots, roots5, 96, cudaMemcpyHostToDevice);
     //   status = cudaMalloc((void**)&d_a, sizeof(aa));
    //    status = cudaMalloc((void**)&d_b, sizeof(bb));
     //   status = cudaMalloc((void**)&d_bits, sizeof(bits));
     //   cudaMemcpy(d_a, aa, sizeof(aa), cudaMemcpyHostToDevice);
    //    cudaMemcpy(d_b, bb, sizeof(bb), cudaMemcpyHostToDevice);
     //   cudaMemcpy(d_bits, bt, sizeof(bits), cudaMemcpyHostToDevice);




    //    char colors[20][3][3] = {{255, 204, 229},{204, 204, 255},{204, 255, 255},{204, 255, 204},{255, 255, 204},{255, 153, 204},{204, 153, 255},{153, 153, 255},{204, 255, 153},{255, 102, 102},{255, 255, 102},{051, 051, 255},{051, 255, 051},{255, 255, 051},{255, 051, 051},{255, 000, 127},{000, 102, 204},{000, 204, 102},{102, 204, 000},{204, 102, 000}};
    //    char colors[20][3][3] = {{'255', '204', '229'},{'204', '204', '255'},{'204', '255', '255'},{'204', '255', '204'},{'255', '255', '204'},{'255', '153', '204'},{'204', '153', '255'},{'153', '153', '255'},{'204', '255', '153'},{'255', '102', '102'},{'255', '255', '102'},{'051', '051', '255'},{'051', '255', '051'},{'255', '255', '051'},{'255', '051', '051'},{'255', '000', '127'},{'000', '102', '204'},{'000', '204', '102'},{'102', '204', '000'},{'204', '102', '000'}};
    char* colors = new char[20 * 12];
    char* colors2 = new char[20 * 12];
    //240
 //   colors= { {"255 204 229 "},{"204 204 255"},{"204 255 255"},{"204 255 204"},{"255 255 204"},{"255 153 204 "},{"204 153 255"},{"153 153 255"},{"204 255 153"},{"255 102 102"},{"255 255 102"},{"051 051 255 "},{"051 255 051 "},{"255 255 051 "},{"255 051 051 "},{"255 000 127 "},{"000 102 204 "},{"000 204 102 "},{"102 204 000 "},{"204 102 000 "} };
    colors2 = { "255 204 229 204 204 255 204 255 255 204 255 204 255 255 204 255 153 204 204 153 255 153 153 255 204 255 153 255 102 102 255 255 102 051 051 255 051 255 051 255 255 051 255 051 051 255 000 127 000 102 204 000 204 102 102 204 000 074 112 150 " };
    colors = { "255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 255 000 000 000 153 153 255 204 255 153 255 102 102 255 255 102 051 051 255 051 255 051 255 255 051 255 051 051 255 000 127 000 102 204 000 204 102 102 204 000 074 112 150 " };


    /*
    ofstream img("pic.ppm");
    img << "P3" << endl;
    img << width << " " << width << endl;
    img << "255" << endl;
    cudaMemcpy(lines, d_lines, sizeof(lines), cudaMemcpyDeviceToHost);
    for(int x=0;x<pixs;x++)
        for (int y = 0; y < pixs; y++)
        {




        }
        */

        // Add vectors in parallel.
    cudaError_t cudaStatus = please(picks);
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "addWithCuda failed!");
        return 1;
    }


    FILE* we = fopen("text.ppm", "w");
    fprintf(we, outputstart);

    /*
    HANDLE hfile;
    hfile = CreateFile("Text.ppm",               // file to open
        GENERIC_WRITE,          // open for reading
        FILE_SHARE_READ,       // share for reading
        NULL,                  // default security
        OPEN_EXISTING,         // existing file only
        FILE_ATTRIBUTE_NORMAL, // normal file
        NULL);
    BOOL bErrorFlag = FALSE;

    DWORD dwBytesWritten = 0;
    DWORD dwBytesToWrite = (DWORD)strlen(outputstart);
    bErrorFlag = WriteFile(
        hfile,           // open file handle
        outputstart,      // start of data to write
        dwBytesToWrite,  // number of bytes to write
        &dwBytesWritten, // number of bytes that were written
        NULL);            // no overlapped structure

    */
    //    char* yes = new char[(pixs *pixs* 12)];
    char* no = new char[pixs * 12 - 3];
    unsigned long long int well = 0;
    unsigned long long int wrote = 0;
    //194,310,912
 //   dwBytesWritten = dwBytesToWrite;
 //   dwBytesToWrite = (DWORD)strlen(no);
//    dwBytesToWrite = pixs * 12;
    for (unsigned long long int e = 0; e < pixs; e++)
    {
        for (unsigned long long int ee = 0; ee < pixs; ee++)
        {
            well = picks[e * pixs + ee];
            //there are pixs*pixs elements, we need to read element pixs when e=1, ee=2
            //read e=2 ee=20 needs 8064
            //to get 16192576th element, we get 4023*pixs+pixs=16199552+pixs=16192576
            for (int eee = 0; eee < 12; eee++)
            {

                no[wrote] = colors2[(well * 12) + eee];
                wrote++;

            }



        }
        no[wrote] = '\n';
        fprintf(we, no);
        /*
        bErrorFlag = WriteFile(
            hfile,           // open file handle
            no,      // start of data to write
            dwBytesToWrite,  // number of bytes to write
            &dwBytesWritten, // number of bytes that were written
            NULL);            // no overlapped structure

        dwBytesWritten = dwBytesWritten+dwBytesToWrite;
        */
        wrote = 0;
    }

    //   FILE *file;
     //  file = fopen("Text.txt", "w");
    //   fprintf(file,yes);

    fclose(we);
    //  bErrorFlag = CloseHandle(hfile);

      // cudaDeviceReset must be called before exiting in order for profiling and
      // tracing tools such as Nsight and Visual Profiler to show complete traces.
    cudaStatus = cudaDeviceReset();
    if (cudaStatus != cudaSuccess) {
        fprintf(stderr, "cudaDeviceReset failed!");
        return 1;
    }
   
 
    return 0;
}


