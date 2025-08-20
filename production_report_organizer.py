#!/usr/bin/env python3
"""
Production Report Organizer
Automatically organizes production reports by month into respective folders.
"""

import os
import re
import shutil
from datetime import datetime
from pathlib import Path
import logging

# Configuration
DOCUMENTS_PATH = r"C:\Users\Packing\Documents"
LOG_FILE = os.path.join(DOCUMENTS_PATH, "production_report_organizer.log")

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler(LOG_FILE),
        logging.StreamHandler()
    ]
)

def create_monthly_folders():
    """Create monthly folders if they don't exist"""
    months = {
        "Jan": "01", "Feb": "02", "Mar": "03", "Apr": "04",
        "May": "05", "Jun": "06", "Jul": "07", "Aug": "08",
        "Sep": "09", "Oct": "10", "Nov": "11", "Dec": "12"
    }
    
    current_year = datetime.now().year
    folders_created = []
    
    for month_name, month_num in months.items():
        if month_name in ["Feb"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Mar"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Apr"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["May"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Jun"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Jul"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Aug"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Sep"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Oct"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Nov"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        elif month_name in ["Dec"]:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        else:
            folder_name = f"Production Report {month_num} {month_name} {current_year}"
        
        folder_path = os.path.join(DOCUMENTS_PATH, folder_name)
        if not os.path.exists(folder_path):
            os.makedirs(folder_path)
            folders_created.append(folder_name)
            logging.info(f"Created folder: {folder_name}")
    
    return folders_created

def parse_production_report_filename(filename):
    """Parse production report filename to extract date information"""
    # Patterns for different filename formats
    patterns = [
        # Production Report 01 Feb 2025.pdf
        r'Production Report (\d{1,2}) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{4})\.pdf',
        # Production Report 01 January 2025.pdf  
        r'Production Report (\d{1,2}) (January|February|March|April|May|June|July|August|September|October|November|December) (\d{4})\.pdf',
        # Production Report 01 MAY 2025.pdf
        r'Production Report (\d{1,2}) (JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC) (\d{4})\.pdf',
        # Production Report 01 June  2025.pdf (with extra spaces)
        r'Production Report (\d{1,2}) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+(\d{4})\.pdf',
        # Production Report 01  July 2025.pdf (with extra spaces)
        r'Production Report (\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{4})\.pdf',
    ]
    
    for pattern in patterns:
        match = re.match(pattern, filename, re.IGNORECASE)
        if match:
            day = match.group(1)
            month = match.group(2).lower()
            year = match.group(3)
            return day, month, year
    
    return None, None, None

def get_target_folder(month, year):
    """Get the target folder name based on month and year"""
    month_mapping = {
        'jan': '01', 'january': '01',
        'feb': '02', 'february': '02', 
        'mar': '03', 'march': '03',
        'apr': '04', 'april': '04',
        'may': '05',
        'jun': '06', 'june': '06',
        'jul': '07', 'july': '07',
        'aug': '08', 'august': '08',
        'sep': '09', 'september': '09',
        'oct': '10', 'october': '10',
        'nov': '11', 'november': '11',
        'dec': '12', 'december': '12'
    }
    
    month_num = month_mapping.get(month.lower())
    if not month_num:
        return None
    
    # Map to existing folder names based on your current structure
    folder_mapping = {
        '02': f'Production Report 02 Feb {year}',
        '03': f'Production Report 03 Mar {year}', 
        '04': f'Production Report 04 Apr {year}',
        '05': f'Production Report 05 May {year}',
        '06': f'Production Report 06 Jun {year}',
        '07': f'Production Report 07 Jul {year}',
        '08': f'Production Report 08 Aug {year}',
        '09': f'Production Report 09 Sep {year}',
        '10': f'Production Report 10 Oct {year}',
        '11': f'Production Report 11 Nov {year}',
        '12': f'Production Report 12 Dec {year}',
    }
    
    return folder_mapping.get(month_num)

def organize_reports():
    """Main function to organize production reports"""
    logging.info("Starting production report organization...")
    
    if not os.path.exists(DOCUMENTS_PATH):
        logging.error(f"Documents path does not exist: {DOCUMENTS_PATH}")
        return
    
    # Create monthly folders
    create_monthly_folders()
    
    moved_files = 0
    skipped_files = 0
    
    # Get all files in documents folder
    try:
        for filename in os.listdir(DOCUMENTS_PATH):
            file_path = os.path.join(DOCUMENTS_PATH, filename)
            
            # Skip if it's a directory or not a PDF
            if os.path.isdir(file_path) or not filename.lower().endswith('.pdf'):
                continue
            
            # Skip if not a production report
            if not filename.startswith('Production Report'):
                continue
            
            # Parse filename
            day, month, year = parse_production_report_filename(filename)
            
            if not all([day, month, year]):
                logging.warning(f"Could not parse filename: {filename}")
                skipped_files += 1
                continue
            
            # Get target folder
            target_folder_name = get_target_folder(month, year)
            if not target_folder_name:
                logging.warning(f"No target folder mapping for {month} {year}")
                skipped_files += 1
                continue
            
            target_folder_path = os.path.join(DOCUMENTS_PATH, target_folder_name)
            
            # Create target folder if it doesn't exist
            if not os.path.exists(target_folder_path):
                os.makedirs(target_folder_path)
                logging.info(f"Created target folder: {target_folder_name}")
            
            # Move the file
            target_file_path = os.path.join(target_folder_path, filename)
            
            # Skip if file already exists in target location
            if os.path.exists(target_file_path):
                logging.info(f"File already exists in target location: {filename}")
                continue
            
            try:
                shutil.move(file_path, target_file_path)
                logging.info(f"Moved: {filename} → {target_folder_name}")
                moved_files += 1
            except Exception as e:
                logging.error(f"Failed to move {filename}: {str(e)}")
                skipped_files += 1
    
    except Exception as e:
        logging.error(f"Error accessing documents folder: {str(e)}")
        return
    
    logging.info(f"Organization complete. Moved: {moved_files}, Skipped: {skipped_files}")

if __name__ == "__main__":
    try:
        organize_reports()
    except Exception as e:
        logging.error(f"Script failed with error: {str(e)}")
        raise