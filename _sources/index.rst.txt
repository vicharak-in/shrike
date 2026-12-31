.. _shrike-home:

.. rst-class:: lead

##############################################
 Welcome to the Shrike documentation!
##############################################

Shrike is a family of low-cost development boards that pair an FPGA with a host microcontroller. The family includes three boards:

1. Shrike-lite (FPGA with RP2040) 
2. Shrike      (FPGA with RP2350)
3. Shrike-fi   (FPGA with ESP32-S3)
 
We designed Shrike for learners, makers, and hobbyists who want to explore FPGAs, reconfigurable computing, and heterogeneous computing.

.. image:: ./../asset/shrike_block.svg
   :width: 100%
   :align: center

.. toctree::
   :glob:
   :caption: Contents
   :titlesonly:

   Introduction <introduction>
   Hardware Overview <hardware_overview>
   Getting Started <getting_started> 
   Tools Setup <tools_setup_guide>
   Generating Bitstream <generating_your_first_bitstream>
   Verilog Style Guide <verilog_style_guide>      
   Shrike Pinouts <shrike_pinouts>
   Shrike CLI Guide <shrike_cli_guide>
   Examples <examples>
   Reading List <reading_list>
   

.. note::

   We welcome contributions and bug reports through our `GitHub
   repository <https://github.com/vicharak-in/shrike>`_.

Acknowledgements
================

The open-source FPGA flow for Shrike comes from `open-shrike <https://github.com/Project-Inkwell/open-shrike>`_ by `Project Inkwell <https://github.com/Project-Inkwell>`_. Thank you to its authors and contributors for making it possible to build for Shrike with open-source tools only.
