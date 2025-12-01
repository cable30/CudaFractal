#include <math.h>
#include <string>
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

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