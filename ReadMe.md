<!-- No Heading Fix -->

This is the MATLAB implementation for my undergraduate summer internship project on online signature verification with fuzzy modeling:

- [paper](https://ietresearch.onlinelibrary.wiley.com/doi/10.1049/iet-bmt.2012.0048)
- [pdf](docs/online_signature_verification_iet_biometrics14.pdf)

There are two main scripts in this repo - [fuzzyOSVwithDTW](fuzzyOSVwithDTW.m) and [fuzzyOSVwithoutDTW.m](fuzzyOSVwithoutDTW.m) - for running the proposed method with and without dynamic time warping (DTW).

More details about using these scripts are within the scripts and can be accessed by running:
```
help fuzzyOSVwithDTW
```
or
```
help fuzzyOSVwithoutDTW
```
Two different datasets - [SUSIG](https://dl.acm.org/doi/10.5555/1666501.1666504) and [SVC2004](https://cse.hkust.edu.hk/svc2004/) - are included with this repo as a [single zip file](data.zip).
