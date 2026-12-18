# Blue-Team-Tools
This contains a list of Blue Team Tools that I use daily, and have stored here for reference.


## Malware Analysis
Malware Analysis is a broad scope. My aim is to extract IOC's to use for further threat hunting and detection through both static and dynamic analysis.

### What I use

I use a suite of VM's for my Analysis that references the environments that I work with. The main testing ground is done on a Windows 7 VM with no AV installed. Then another Windows 7 VM with all the corporate security tools installed. Aditionally I will also use the Ubuntu VM mentioned in the below section for Network Traffic Analysis.

Alternatives to these machines include using Fire Eye's "Flare VM", which comes pre installed with many useful tools that I have not listed here. I am still in the process of testing the VM, though it does allow for easier network forensics without the use of a second VM running iNetSim.

#### Static Analysis
- Notepad ++:	
	- Advanced text editor, used in order to view any javascript files.
- IDA Pro Free:
	- x86 Disassembler.
- Ollydbg:
	- x86 Disassembler.
- WinDbg:
	-  x86-based, x64-based, or ARM debugger.
- IlSpy:
	- .NET decompiler.
- CFF Explorer:
	- PE Editor.
- PE View:
	- PE File Viewer.
- PEID:
	- Used to determine if a file is packed, and other basic info.
- Resource Hacker:
	- Allows us to view the resources that an executable file calls.
- CRITS:
	- Malware analysis and IOC storage platform. Handy for quick analysis on Malware.
	- Can extract macros and javascript embedded in documents
- Malzilla:
	- Malware hunting tool.
- Streams:
	- Sys internals tool for viewing Alternative Data Streams attached to files.
#### Dynamic Analysis
- Malwr.com:
	- Website where you can upload your sample and detonate it in a virtual sanbox.
- Hybrid-analysis.com
	- Website where you can upload your sample and detonate it in a virtual sandbox.
- Wireshark:
	- Network Traffic Analysis Tool.
- Fiddler:
	- Web debugging tool.
- Process Explorer:
	- Shows a live process tree.
- Process Monitor:
	- Shows real time file system modifications and registry edits.
- Regshot:
	- Can take a before and after snapshot of your registry.
- Network Traffic Analysis VM:
	- See related section.
- Volatility:
	- Memory forensics.
- Hijack This:
	- Browser Helper Object Tool.
- iNetSim:
	- Internet Simulator.


## Network Traffic Analysis
Traffic analysis can cover both PCAP data and Flow data. Here I am focusing on analyzing PCAP Data, as my use of Flow data is concerned mostly with hunting and monitoring.

### What I use

All of the Traffic Analysis that I perform is done on a Ubuntu VM running the below tools. Most often when Analyzing a PCAP I use Wireshark and Network Miner side by side.

- Wireshark:
	- Graphical PCAP Analysis Tool
- TCPDump:
	- Command line based PCAP Analysis Tool
- Network Miner:
	- PCAP Parser and Analyzer
- Snort:
	- Intrusion Detection System
- Bro:
	- Intrusion Detection System
- Whois Lookup

## Windows Forensics
- Eric Zimmerman's Tools
    - A collection of powerful Windows forensic utilities for parsing event logs, registry hives, prefetch files, and many other artifacts. Use Get-ZimmermanTools to download all programs at once and keep your tool set current.
- KAPE
    - A triage and evidence collection tool that quickly gathers and processes targeted data from live or mounted systems.
- Arsenal Image Mounter
    - Mounts forensic disk images in Windows, allowing you to interact with evidence as if it were a local disk.
- FTK Imager
    - A trusted tool for acquiring forensic images, viewing disk contents, and exporting individual files or folders from evidence.
- RegRipper 3.0 | RegRipper 4.0
    - Extracts and interprets data from Windows registry hives using plugin-based parsing for key forensic artifacts. You may use either version for this course, but RegRipper 3.0 is more widely adopted.
- Sysinternals Suite
    - A comprehensive suite of system utilities from Microsoft for monitoring, troubleshooting, and analyzing Windows internals.
- PhotoRec
    - An open-source tool for carving deleted files from a variety of file systems.
- NirSoft BrowsingHistoryView
    - Aggregates browsing history from multiple browsers and profiles into a single, easy-to-read view.
- Thumbs Viewer
    - Parses legacy `Thumbs.db` files used by older versions of Windows to store thumbnail images.
- Thumbcache Viewer
    - Displays and exports thumbnail images stored in Windows thumbnail cache databases.
	- IP Address Lookup Tool
