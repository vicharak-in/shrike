(tools_setup_guide)=

# Setting Up the Tools for Shrike

Shrike boards pair a Renesas SLG47910 ForgeFPGA with a host microcontroller.

Install these two tools on your computer:

1. Go Configure Software Hub for FPGA development
2. Thonny IDE for working with MicroPython on the microcontroller


## 1. Setting Up the Go Configure Software Hub

Renesas provides Go Configure Software Hub free of charge. You need a Renesas account to download it.


 1. Open the [Go Configure Software Hub download page](https://www.renesas.com/en/software-tool/go-configure-software-hub).

    <div align="center">
    
     <img src="./images/tools_setup/goconfig_landing_page.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 2. Select the download for your operating system.
   
     <div align="center">
    
     <img src="./images/tools_setup/software_OS.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 3. Sign in or select **Register** to create an account.

    <div align="center">
    
     <img src="./images/tools_setup/renesas_login.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 4. If you registered, complete the form and verify your email address.

    <div align="center">
    
     <img src="./images/tools_setup/renesas_register.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 5. Return to the download page and sign in. If the download does not start automatically, select the link again.

 6. Run the installer on your computer.



## 2. Setting up Thonny IDE

Use Thonny to run MicroPython programs on the board’s microcontroller.

 1. Visit the [Thonny website](https://thonny.org/).

    <div align="center">
    
     <img src="./images/tools_setup/thonny.png" alt="Thonny download page" width="80%">
    
    </div>

 2. Download and install the version for your operating system.


On Debian, Raspbian, Ubuntu, or Mint, you can install Thonny with `sudo apt install thonny`.
