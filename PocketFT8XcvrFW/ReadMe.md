#BUILD
PocketFT8XcvrFW builds using Visual Studio Code and PlatformIO over Ubuntu 26.04 LTS

##VISUAL STUDIO CODE EXTENSIONS
* Emacs Friendly Key Maps
* C/C++ IntelliSence
* C/C++ Extensions
* C/C++ Themes
* CMake
* Git Graph
* OpenSCAD Language
* PlatformIO IDE

##MANIFEST
~/include	*.h files common to project src and libraries
~/src		*.cpp and *.h files comprising the project sources
~/lib		*.cpp and *.h files comprising the custom libraries used by project src

##DEPENDENCIES
* Teensy41		        PlatformIO installs this platform
* Adafruit GPS Library	Installed by PlatformIO
* ArduinoJson		    Installed by PlatformIO
* PU2CLR SI4735		    Installed by PlatformIO

##NOTES
* The firmware has built in the past on MacOS but may require tweeks to platformio.ini

