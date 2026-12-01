//Kernel for our function, 
#include <cstdint>
cudaError_t readMatchFlag(unsigned int* found);

__global__ void MD5BreakerKernel(uint64_t * hps, uint8_t * hashPassword, long long offset);

__host__ __device__ void MD5(const uint8_t * data, size_t length, uint8_t hash[16]);

__device__ void wordGen(long long uniqueNum, char *word, int& length);