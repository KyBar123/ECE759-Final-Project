#include <iostream>
#include <string>
#include <cmath>
#include <vector>
#include "MD5.cuh"

#define MAX_PWD_LENGTH 9
int main(int argc, char* argv[]) {

    //check arg
    if (argc != 2) {
        std::cerr << "Usage: " << argv[0] << " <string>\n";
        return 1;
    }

    std::string passcode = argv[1];
	
	
	
	//INSERT FOR OFFSET 
	/****************
		Writing up possible for loop set up:
			long long limit = super large number
			
			Threads = X
			Blocks = Y
			sectionSize = X*Y;
			
			~~timing sections here~~
			
			for(int offset = 0; offset < limit; offset += sectionSize){
				MD5BreakerKernel<<<blocks, 1024>>>(hps, offset, cudaHash, foundPwd);
				if(foundPWD==!NULL) break;
			}
	
	*****************/

    uint64_t * hps;
    unsigned int done_local = 0;
    //We need to set a number high enough to reach our intended password test limit
	//INSERT FOR OFFSET 
	//long sectionSize = 62^7
    float threads = 0;
    for(int i=1; i<= MAX_PWD_LENGTH; i++){
        threads += pow(62, i);
    }
    long long blocks = (threads / 1024.0) +1;
    constexpr int max_blocks = 4096;
    std::vector<uint64_t> hps_local(max_blocks);
    uint8_t * cudaHash;

    //AI ASSITED: HPS Calculation setup
    const size_t hps_bytes = hps_local.size() * sizeof(hps_local[0]);
    const cudaError_t hps_alloc = cudaMalloc((void**)&hps, hps_bytes);
    if (hps_alloc != cudaSuccess) {
        std::cerr << "Could not allocate hash counters: " << cudaGetErrorString(hps_alloc) << '\n';
        return 1;
    }
    cudaMalloc((void**)&cudaHash, 16*sizeof(uint8_t));
	
	//INSERT FOR OFFSET 	//cudaMalloc((void**)&offset, sizeof(long long));

    uint8_t md5Hash[16];
    MD5(reinterpret_cast<const uint8_t*>(passcode.data()), passcode.length(), md5Hash);

    cudaMemcpy(cudaHash, &md5Hash, sizeof(md5Hash), cudaMemcpyHostToDevice);
	
	/*************Variables To Prepare For The Hash**************************************************
		1 Variable to hold the hash to compare to
		2 Variable to pull the string out of	
	
	//we need to make the hash to compare against 
	//this value must be able to be pointed to by our kernels. 
		//Will need to load this value into the memory for kernels to use.
	uint8_t md5HashHost[16];
	uint8_t md5HashDevice[16];
	MD5(passcode, md5HashHost);	
	
	//Need to validate if "sizeof(uint8_t) * (16)" will work for certian, but we can adjust it as needed
	cudaMalloc((void**)&md5HashDevice, sizeof(uint8_t) * (16));
	cudaMemcpy(md5HashDevice, &md5HashHost, sizeof(uint8_t) * (16), cudaMemcpyHostToDevice);
	
	//also need to pull a string out of the hash
	****************************************************/

	//timing starts here
    cudaEvent_t start = nullptr;
    cudaEvent_t stop = nullptr;
    cudaError_t status = cudaEventCreate(&start);
    if (status == cudaSuccess) status = cudaEventCreate(&stop);

    long long offset = 0;
    uint64_t total_hashes = 0;
    double ms = 0;
    // AI ASSISTED: hash calculation and support for large passcodes
    while (status == cudaSuccess && blocks >= max_blocks) {
        status = cudaEventRecord(start);
        if (status != cudaSuccess) break;
        MD5BreakerKernel<<<max_blocks, 1024>>>(hps, cudaHash, offset);
        status = cudaGetLastError();
        if (status == cudaSuccess) status = cudaEventRecord(stop);
        if (status == cudaSuccess) status = cudaEventSynchronize(stop);
        float batch_ms = 0;
        if (status == cudaSuccess) status = cudaEventElapsedTime(&batch_ms, start, stop);
        if (status == cudaSuccess) {
            status = cudaMemcpy(hps_local.data(), hps, hps_bytes, cudaMemcpyDeviceToHost);
        }
        if (status != cudaSuccess) break;

        for (uint64_t hashes : hps_local) {
            total_hashes += hashes;
        }
        ms += batch_ms;
        offset++;
        blocks -= max_blocks;
        status = readMatchFlag(&done_local);
        if (status != cudaSuccess || done_local != 0) {
            break;
        }
    }

    if (start) cudaEventDestroy(start);
    if (stop) cudaEventDestroy(stop);
    cudaFree(hps);
    cudaFree(cudaHash);

    if (status != cudaSuccess) {
        std::cerr << "Could not measure hash throughput: " << cudaGetErrorString(status) << '\n';
        return 1;
    }
    const double hps_total = ms > 0 ? total_hashes * 1000.0 / ms : 0.0;
    std::cout << "Execution Time: " << ms << std::endl;
    std::cout << "Hashes per Second: " << hps_total << std::endl;
     
}