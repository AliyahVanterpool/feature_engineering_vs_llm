#!/bin/bash

# Folder Paths
input_folders=(
"cleaned_text_no_sc/training_data_set/german"
"cleaned_text_no_sc/training_data_set/spanish"
"cleaned_text_no_sc/blind_data_set/german"
"cleaned_text_no_sc/blind_data_set/spanish"
)

# Output Directory
output_folder="mlu_counts_no_sc"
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

        # Initialize variables
        utterances=0
        tokens=0
        mlu=0

        # Process and clean the text
        cleaned_text=$(sed -E 's/([.!?]+) +/\1\n/g' < "$file"|\
            # Remove any extra spaces from beginning of lines
	    sed -E 's/^ +//g'|\
	    # Grep only lines with text
            grep .|\
	    # Remove ending punctuation
            sed 's/[.!?]//g'
)

        # Check if clean text is non-empty
        if [[ -n "$cleaned_text" ]]; then
            # Calculate utterances
            utterances=$(echo "$cleaned_text" | wc -l)

            # Calculate tokens
            tokens=$(echo "$cleaned_text" | wc -w)

            # Calculate Mean Length of Utterance (MLU)
            if [[ "$utterances" -gt 0 ]]; then
                mlu=$(awk -v tokens="$tokens" -v utterances="$utterances" 'BEGIN {print tokens / utterances}')
            fi

            # Save metrics to output
            {
                echo "File: $file"
                echo "Number of Utterances: $utterances"
                echo "Number of Tokens: $tokens"
                echo "Mean Length of Utterance (MLU): $mlu"
            } > "$output_file"

            echo "Metrics saved to $output_file"
        else
            echo "Changes cannot be made in txt files"
        fi
    done
done

