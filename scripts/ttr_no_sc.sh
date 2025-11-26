# Folder Paths
input_folders=(
"cleaned_text_no_sc/training_data_set/german"
"cleaned_text_no_sc/training_data_set/spanish"
"cleaned_text_no_sc/blind_data_set/german"
"cleaned_text_no_sc/blind_data_set/spanish"
)

# Output Directory
output_folder="type_token_ratio_no_sc"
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
	types=0
	tokens=0
	ttr=0
		
        # Process and clean the text
        cleaned_text=$(sed -E 's/([.!?]+) +/\1\n/g' < "$file" |\
            # Remove any extra spaces from beginning of lines
	    sed -E 's/^ +//g'| 
	    # Grep only lines with text
	    grep .|
	    # Remove special characters
	    sed 's/[.-\/,]//g'|
	    # Remove ending punctuation
	    sed 's/[.!?]//g'
)		
		
        # Check if clean text is non-empty
        if [[ -n "$cleaned_text" ]]; then
            # Calculate types
	    types=$(echo "$cleaned_text"|tr ' ' '\n'|sort -u|wc -l)

	    # Calculate tokens
	    tokens=$(echo "$cleaned_text"|wc -w)

	    # Calculate type/token ratio
	    ttr=$(awk -v types="$types" -v tokens="$tokens" 'BEGIN {print types / tokens}')

	    # Save metrics to output
	    {
		    echo "File: $file"
		    echo "Number of Types: $types"
		    echo "Number of Tokens: $tokens"
		    echo "Type/Token Ratio: $ttr"
	    } > "$output_file"

            echo "Metrics saved to $output_file"
        else
            echo "Changes cannot be made in txt files"
        fi
    done
done
