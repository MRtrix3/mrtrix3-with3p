#!/usr/bin/env python3

import os
import pathlib
import shutil
import sys

# Delete all filesystem entries that are not in the list of items to be preserved

def main():

    if len(sys.argv) != 3:
        sys.stderr.write(f'Usage: {sys.argv[0]} <directory> <filelist>\n')
        sys.exit(1)
    root_dir = pathlib.Path(sys.argv[1])
    with open(sys.argv[2], 'r') as infile:
        filelist = infile.readlines()
    
    # Create a dictionary representing the filesystem structure
    # This would reduce the number of comparisons that need to be performed
    #   when deciding whether to delete an individual file / directory
    to_preserve = {}
    for item in filelist:
        item = item.rstrip('\n')
        current_dict_location = to_preserve
        # Skip "./"; skip filename
        for segment in item.split(os.sep)[1:-1]:
            if not segment in current_dict_location:
                current_dict_location[segment] = {}
            current_dict_location = current_dict_location[segment]
        # Easiest way to permit both filenames and directories at any level of the hierarchy
        #   is just to create an entry in the dict that maps to None
        current_dict_location[item.split(os.sep)[-1]] = None
        
    # Walk over the directory structure,
    #   deleting entries as we go
    for (dirpath, dirnames, filenames) in os.walk(root_dir):
        dictparts = pathlib.Path(dirpath).relative_to(root_dir)
        current_dict_location = to_preserve
        if dictparts.parts:
            for segment in dictparts.parts[(1 if dictparts.parts[0] == dictparts.root else 0):]:
                current_dict_location = current_dict_location[segment]
        sys.stderr.write(f'Raw directory path: {dirpath}\n')
        sys.stderr.write(f'Relative directory parts: {dictparts}\n')
        sys.stderr.write(f'Items in dictionary: {current_dict_location}\n')
        for dirname in dirnames:
            if not dirname in current_dict_location:
                fullpath = os.path.join(dirpath, dirname)
                if os.path.islink(fullpath):
                    os.remove(fullpath)
                else:
                    shutil.rmtree(fullpath)
        for filename in filenames:
            if not filename in current_dict_location:
                os.remove(os.path.join(dirpath, filename))
    
    


if __name__ == '__main__':
    main()
