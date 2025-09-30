#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Conda Installer - Handles Miniconda installation and initial setup
"""

import os
import sys
import subprocess
import logging
import time
from pathlib import Path
from conda_downloader import CondaDownloader

class CondaInstaller:
    """Handles Miniconda installation operations"""
    
    def __init__(self, ai_env_path: Path, logs_path: Path):
        self.ai_env_path = ai_env_path
        self.logs_path = logs_path
        self.logger = logging.getLogger(__name__)
        
        # Paths
        self.conda_path = ai_env_path / "Miniconda"
        self.conda_exe = self.conda_path / "Scripts" / "conda.exe"
        
        # Downloader
        self.downloader = CondaDownloader(ai_env_path, logs_path)
        
    def install(self) -> bool:
        """Install Miniconda"""
        try:
            self.logger.info("Starting Miniconda installation")
            
            # Download Miniconda installer
            installer_path = self.downloader.download_miniconda()
            if not installer_path:
                return False
            
            self.installer_path = installer_path
            
            # Install Miniconda
            if not self._install_miniconda():
                return False
            
            # Verify installation
            if not self._verify_installation():
                return False
            
            # Initialize conda and accept TOS
            if not self._initialize_conda():
                return False
            
            self.logger.info("Miniconda installation completed successfully")
            return True
            
        except Exception as e:
            self.logger.error(f"Error installing Miniconda: {e}")
            return False
    
    def _install_miniconda(self) -> bool:
        """Install Miniconda using multiple methods"""
        try:
            self.logger.info(f"Installing Miniconda to: {self.conda_path}")
            print("Installing Miniconda (this may take a few minutes)...")
            
            # Create installation directory
            self.conda_path.mkdir(parents=True, exist_ok=True)
            
            # Try different installation methods
            success = False
            
            # Method 1: Standard silent installation
            print("Attempting standard silent installation...")
            if self._try_silent_install():
                success = True
            
            # Method 2: Interactive installation with timeout
            if not success:
                print("Silent installation failed, trying interactive mode...")
                if self._try_interactive_install():
                    success = True
            
            if not success:
                self.logger.error("All installation methods failed")
                return False
            
            self.logger.info("Miniconda installed successfully")
            return True
            
        except Exception as e:
            self.logger.error(f"Error installing Miniconda: {e}")
            return False
    
    def _try_silent_install(self) -> bool:
        """Try silent installation"""
        try:
            cmd = [
                str(self.installer_path),
                "/InstallationType=JustMe",
                "/RegisterPython=0",
                "/S",  # Silent installation
                f"/D={self.conda_path}"
            ]
            
            self.logger.info(f"Running command: {' '.join(cmd)}")
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
            
            if result.returncode != 0:
                self.logger.warning(f"Silent installation returned code {result.returncode}")
                return False
            
            return self._wait_for_installation()
            
        except subprocess.TimeoutExpired:
            self.logger.error("Silent installation timed out")
            return False
        except Exception as e:
            self.logger.error(f"Silent installation error: {e}")
            return False
    
    def _try_interactive_install(self) -> bool:
        """Try interactive installation"""
        try:
            cmd = [
                str(self.installer_path),
                "/InstallationType=JustMe",
                "/RegisterPython=0",
                f"/D={self.conda_path}"
            ]
            
            process = subprocess.Popen(
                cmd,
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            
            try:
                stdout, stderr = process.communicate(timeout=300)
                
                if process.returncode != 0:
                    self.logger.warning(f"Interactive installation returned code {process.returncode}")
                    return False
                
                return self._wait_for_installation()
                
            except subprocess.TimeoutExpired:
                process.kill()
                self.logger.error("Interactive installation timed out")
                return False
                
        except Exception as e:
            self.logger.error(f"Interactive installation error: {e}")
            return False
    
    def _wait_for_installation(self) -> bool:
        """Wait for installation to complete"""
        try:
            max_wait = 300  # 5 minutes
            wait_time = 0
            
            while not self.conda_exe.exists() and wait_time < max_wait:
                time.sleep(5)
                wait_time += 5
                print(f"Waiting for installation to complete... ({wait_time}s)")
            
            if not self.conda_exe.exists():
                self.logger.error("Conda executable not found after installation")
                return False
            
            return True
            
        except Exception as e:
            self.logger.error(f"Error waiting for installation: {e}")
            return False
    
    def _verify_installation(self) -> bool:
        """Verify conda installation"""
        try:
            if not self.conda_exe.exists():
                self.logger.error("Conda executable not found")
                return False
            
            # Test conda command
            result = subprocess.run([str(self.conda_exe), "--version"], 
                                  capture_output=True, text=True, timeout=30)
            
            if result.returncode != 0:
                self.logger.error(f"Conda verification failed: {result.stderr}")
                return False
            
            conda_version = result.stdout.strip()
            self.logger.info(f"Conda verified: {conda_version}")
            print(f"Conda installed: {conda_version}")
            
            return True
            
        except Exception as e:
            self.logger.error(f"Error verifying conda installation: {e}")
            return False
    
    def _initialize_conda(self) -> bool:
        """Initialize conda and accept Terms of Service"""
        try:
            self.logger.info("Initializing conda and accepting Terms of Service")
            print("Configuring conda and accepting Terms of Service...")
            
            # Accept Terms of Service for default channels
            channels_to_accept = [
                "https://repo.anaconda.com/pkgs/main",
                "https://repo.anaconda.com/pkgs/r", 
                "https://repo.anaconda.com/pkgs/msys2"
            ]
            
            for channel in channels_to_accept:
                self.logger.info(f"Accepting TOS for channel: {channel}")
                cmd = [str(self.conda_exe), "tos", "accept", "--override-channels", "--channel", channel]
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                
                if result.returncode != 0:
                    self.logger.warning(f"Failed to accept TOS for {channel}: {result.stderr}")
                else:
                    self.logger.info(f"TOS accepted for {channel}")
            
            # Add conda-forge channel (doesn't require TOS)
            self.logger.info("Adding conda-forge channel")
            cmd = [str(self.conda_exe), "config", "--add", "channels", "conda-forge"]
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
            
            if result.returncode != 0:
                self.logger.warning(f"Failed to add conda-forge channel: {result.stderr}")
            else:
                self.logger.info("conda-forge channel added")
            
            # Set channel priority
            cmd = [str(self.conda_exe), "config", "--set", "channel_priority", "flexible"]
            subprocess.run(cmd, capture_output=True, text=True, timeout=60)
            
            # Initialize conda for cmd
            self.logger.info("Initializing conda for command prompt")
            cmd = [str(self.conda_exe), "init", "cmd.exe"]
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
            
            if result.returncode != 0:
                self.logger.warning(f"Conda init warning: {result.stderr}")
            
            return True
            
        except Exception as e:
            self.logger.error(f"Error initializing conda: {e}")
            return False
    
    def get_conda_exe(self) -> Path:
        """Get path to conda executable"""
        return self.conda_exe

