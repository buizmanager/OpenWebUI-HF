#!/usr/bin/env python3
import os
import shutil
import json
from pathlib import Path
from huggingface_hub import HfApi, Repository, login
import tarfile
import tempfile

class HFStorageSync:
    def __init__(self, repo_id, token=None, data_dir="/app/data"):
        self.repo_id = repo_id  # e.g., "username/open-webui-storage"
        self.data_dir = Path(data_dir)
        self.api = HfApi()
        
        if token:
            login(token=token)
    
    def download_data(self):
        """Download and extract data from HF dataset repo"""
        try:
            print("Downloading data from Hugging Face...")
            
            # Download the data archive
            file_path = self.api.hf_hub_download(
                repo_id=self.repo_id,
                filename="data.tar.gz",
                repo_type="dataset"
            )
            
            # Extract to data directory
            self.data_dir.mkdir(parents=True, exist_ok=True)
            
            with tarfile.open(file_path, 'r:gz') as tar:
                tar.extractall(self.data_dir)
            
            print(f"Data extracted to {self.data_dir}")
            
        except Exception as e:
            print(f"No existing data found or error downloading: {e}")
            self.data_dir.mkdir(parents=True, exist_ok=True)
    
    def upload_data(self):
        """Compress and upload data to HF dataset repo"""
        try:
            print("Uploading data to Hugging Face...")
            
            # Create temporary archive
            with tempfile.NamedTemporaryFile(suffix='.tar.gz', delete=False) as tmp:
                with tarfile.open(tmp.name, 'w:gz') as tar:
                    if self.data_dir.exists():
                        tar.add(self.data_dir, arcname='.')
                
                # Upload to HF
                self.api.upload_file(
                    path_or_fileobj=tmp.name,
                    path_in_repo="data.tar.gz",
                    repo_id=self.repo_id,
                    repo_type="dataset",
                    commit_message="Update Open WebUI data"
                )
                
                # Clean up
                os.unlink(tmp.name)
            
            print("Data uploaded successfully")
            
        except Exception as e:
            print(f"Error uploading data: {e}")

def main():
    import sys
    
    repo_id = os.getenv("HF_STORAGE_REPO", "your-username/open-webui-storage")
    token = os.getenv("HF_TOKEN")
    data_dir = os.getenv("DATA_DIR", "/app/data")
    
    sync = HFStorageSync(repo_id, token, data_dir)
    
    if len(sys.argv) > 1:
        if sys.argv[1] == "download":
            sync.download_data()
        elif sys.argv[1] == "upload":
            sync.upload_data()
        else:
            print("Usage: sync_storage.py [download|upload]")
    else:
        print("Usage: sync_storage.py [download|upload]")

if __name__ == "__main__":
    main()
