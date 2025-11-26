#!/bin/bash

# Folder Paths
input_folders=(
"cleaned_text_no_sc/training_data_set/german"
"cleaned_text_no_sc/training_data_set/spanish"
"cleaned_text_no_sc/blind_data_set/german"
"cleaned_text_no_sc/blind_data_set/spanish"
)

# Output Directory
output_folder="trf_tagger_no_sc"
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

    # Loop through all .txt files in the current folder using a for loop
    for file in "$folder"/*.txt; do
        echo "Processing file: $file"

        # Output filenames
        base_name=$(basename "$file")
        output_file="${output_folder}/${data_set}/${language}/${base_name}"

        # Process the file with spaCy directly in Bash
        python3 - <<END
import spacy

# Load the English POS tagger from spaCy
nlp = spacy.load("en_core_web_trf")

# Define input and output filenames
input_file = """$file"""
output_file = """$output_file"""

# Read the text file
with open(input_file, 'r', encoding='utf-8') as f:
    text = f.read()

# Process the text with spaCy
doc = nlp(text)

# Filter out "SPACE" POS tags and empty tokens
filtered_tokens = []
for token in doc:
    if token.pos_ != "SPACE" and token.text.strip() != "":
        pos_tag = "NUM" if token.text == "NUM" else token.pos_
        filtered_tokens.append(f"{token.text}\t{pos_tag}")

# Prepare the output text (word + POS tag)
tagged_text = "\n".join(filtered_tokens)

# Save the processed text to the output file
with open(output_file, 'w', encoding='utf-8') as f:
    f.write(tagged_text)

print("Processed and saved file to $output_file")
END

        echo "Saved tagged file to $output_file"
    done
done
