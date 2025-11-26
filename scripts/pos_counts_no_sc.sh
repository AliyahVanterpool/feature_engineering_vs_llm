#!/bin/bash

# Folder Paths
input_folders=(
"trf_tagger_no_sc/training_data_set/german"
"trf_tagger_no_sc/training_data_set/spanish"
"trf_tagger_no_sc/blind_data_set/german"
"trf_tagger_no_sc/blind_data_set/spanish"
)

# Output Directory
output_folder="pos_counts_no_sc"
mkdir -p "$output_folder/training_data_set/german" \
         "$output_folder/training_data_set/spanish" \
         "$output_folder/blind_data_set/german" \
         "$output_folder/blind_data_set/spanish"

# Loop through all the input directories
for folder in "${input_folders[@]}"; do
    echo "Processing files in $folder..."

    # Extract language and dataset from the folder path
    language=$(basename "$folder")
    data_set=$(basename "$(dirname "$folder")")

    # Loop through all .txt files in the current folder
    for file in "$folder"/*.txt; do
        echo "Cleaning file: $file"

        # Output filenames
        base_name=$(basename "$file")
        output_file="${output_folder}/${data_set}/${language}/${base_name}"

        # Process and clean the text
        cleaned_text=$(cut -f2 < "$file")

        # Check if clean text is non-empty
        if [[ -n "$cleaned_text" ]]; then
            # Calculate POS tag counts and sort by POS tag
            pos_counts=$(echo "$cleaned_text"|sort|uniq -c|sort -k2)

            # Save metrics to output
            {
                echo "$pos_counts"
            } > "$output_file"

            echo "POS tag counts saved to $output_file"
        else
            echo "No POS tags found in $file"
        fi
    done
done

