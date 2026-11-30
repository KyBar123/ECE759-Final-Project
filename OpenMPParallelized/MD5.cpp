#include <cstdlib>
#include <iostream>
#include <chrono>
#include <cstdint>
#include <string>
#include <iomanip>
#include "MD5.h"

void MD5(std::string password, uint8_t hash[16]){

    //shift amounts for the operations
    static const uint32_t s[64] = {7, 12, 17, 22,  7, 12, 17, 22,  7, 12, 17, 22,  7, 12, 17, 22, 
        5,  9, 14, 20,  5,  9, 14, 20,  5,  9, 14, 20,  5,  9, 14, 20, 
        4, 11, 16, 23,  4, 11, 16, 23,  4, 11, 16, 23,  4, 11, 16, 23,
        6, 10, 15, 21,  6, 10, 15, 21,  6, 10, 15, 21,  6, 10, 15, 21 };
   
    //Assign constants to provide uniqueness for steps that use the same fucntion and shift amount
    // (Or just use the following precomputed table):
    static const uint32_t K[64] = { 0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 
        0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
        0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 
        0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
        0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
        0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
        0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
        0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
        0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
        0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
        0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
        0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
        0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
        0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1, 
        0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
        0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391 };

    //Initialize the 32 bit constants
    uint32_t a0 = 0x67452301;  // A
    uint32_t b0 = 0xefcdab89;  // B
    uint32_t c0 = 0x98badcfe;  // C
    uint32_t d0 = 0x10325476;  // D

    //Save the original passwords length
    uint64_t passLen = static_cast<uint64_t>(password.length());    //Saves password length in bytes
    uint64_t passLenBits = passLen * 8;  //Converts the password length in bytes to bits

    //Add padding
    password += static_cast<char>(0x80);    //Append a single bit to the end of the message
    while ((password.length() * 8) % 512 != 448){   //Add padding until the length is 64 bits less than 512
        password+=static_cast<char>(0x0);
    }

    //Append the length of the password in little endian order to the end of the message
    for (int i = 0; i < 8; i++){
        password += static_cast<char>((passLenBits >> (8 * i)) & 0xff);
    }

    //Break the password into 512 bit blocks
    size_t numBlocks = password.length() / 64;  //512 bit/64 byte blocks
    uint32_t M[16];
    for (size_t j=0; j<numBlocks; j++){
        for (int k=0; k<16; k++){
            size_t base = j*64 + k * 4;
            M[k] =  static_cast<uint32_t>(static_cast<uint8_t>(password[base]))
                | (static_cast<uint32_t>(static_cast<uint8_t>(password[base + 1])) <<  8)
                | (static_cast<uint32_t>(static_cast<uint8_t>(password[base + 2])) << 16)
                | (static_cast<uint32_t>(static_cast<uint8_t>(password[base + 3])) << 24);
        }
        //Initialize the hash value for the block. (The 4 32-bit words - A, B, C, D)
        uint32_t A = a0;
        uint32_t B = b0;
        uint32_t C = c0;
        uint32_t D = d0;
        for (int l=0; l<16; l++){
            uint32_t F, g;
            F = (B & C)| ((~B) & D);
            g = l;
            F = F + A + K[l] + M[g];
            A = D;
            D = C;
            C = B;
            B = B + ((F << s[l]) | (F >> (32 - s[l])));
        }
        for (int m=16; m<32; m++){
            uint32_t F, g;
            F = ((D & B) | ((~D) & C));
            g = (5 * m + 1) % 16;
            F = F + A + K[m] + M[g];
            A = D;
            D = C;
            C = B;
            B = B + ((F << s[m]) | (F >> (32 - s[m])));
        }

        for (int n=32; n<48; n++){
            uint32_t F, g;
            F = (B ^ C ^ D);
            g = (3 * n + 5) % 16;
            F = F + A + K[n] + M[g];
            A = D;
            D = C;
            C = B;
            B = B + ((F << s[n]) | (F >> (32 - s[n])));
        }

        for (int o=48; o<64; o++){
            uint32_t F, g;
            F = (C ^ (B | (~D)));
            g = (7 * o) % 16;
            F = F + A + K[o] + M[g];
            A = D;
            D = C;
            C = B;
            B = B + ((F << s[o]) | (F >> (32 - s[o])));
        }
        //Add the chuncks for this block
        a0 = a0 + A;
        b0 = b0 + B;
        c0 = c0 + C;
        d0 = d0 + D;
    }

    //String the 4 32-bit words together
    uint32_t words[4] = {a0, b0, c0, d0};
    for (int w=0; w<4; w++){
        for (int b=0; b<4; b++){
            hash[w * 4 + b] = ((words[w]) >> (8*b)) & 0xff;
        }
    }

    //for (int printtest=0; printtest<16; printtest++){
        //std::cout << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(mdHash[printtest]);
    //}
}