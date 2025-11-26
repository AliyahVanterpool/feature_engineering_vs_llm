# Folder Paths
input_folders=(
"corefl/german"
"corefl/spanish"
)

# Output Directory
output_folder="cleaned_text_no_punct"
mkdir -p "${output_folder}/training_data_set/german" \
	 "${output_folder}/training_data_set/spanish" \
	 "${output_folder}/blind_data_set/german" \
	 "${output_folder}/blind_data_set/spanish" \

# Blind set files
german_blind_files=(
"de_wr_c1_35_15_14_rb.txt"
"de_wr_c1_23_16_14_mgh.txt"
"de_wr_c1_21_11_14_jb.txt"
"de_wr_c1_20_12_14_mdd.txt"
"de_wr_c1_19_9_14_ak.txt"
"de_wr_c1_18_10_14_hm.txt"
"de_wr_c1_17_8.5_14_ak.txt"
)

spanish_blind_files=(
"es_wr_c1_60_2.5_14_fh.txt"
"es_wr_c1_27_17_14_lsc.txt"
"es_wr_c1_23_17_14_clc.txt"
"es_wr_c1_21_15_14_avs.txt"
"es_wr_c1_21_8_14_lar.txt"
"es_wr_c1_20_12_14_cag.txt"
"es_wr_c1_18_12_14_cbg.txt"
)

# Loop through all the input directories
for folder in "${input_folders[@]}"; do
    echo "Processing files in $folder..."

    # Extract language from the folder path
    language=$(basename "$folder")

    # Set blind list
    if [ "$language" = "german" ]; then
	blind_files=("${german_blind_files[@]}")
    else
	blind_files=("${spanish_blind_files[@]}")
    fi

    # Loop through all .txt files in the current folder
    for file in "$folder"/*_c1_*_*_14_*.txt; do
        base_name=$(basename "$file")

	# Output path
	target_folder="${output_folder}/training_data_set/${language}"
	
	for blind_file in "${blind_files[@]}"; do
	    if [ "$base_name" = "$blind_file" ]; then
	        target_folder="${output_folder}/blind_data_set/${language}"
		break
	    fi
	done

	echo "Cleaning $base_name -> $target_folder"
		
        # Clean lines in $file
	cleaned_text=$(tr 'A-Z' 'a-z' < "$file"|\
		# Convert all new lines into spaces
		tr -s '\n' ' ' |\
		# Remove single quotations from the beginning of words
		sed -E "s/( |'|^)'([a-z0-9])/ \2/g"|\
		# Remove single quotations from the end of words
		sed -E "s/([a-z0-9])'( |\.)/\1\2/g"|\
		# Remove single quotations that appear next to each other
                sed -E "s/([a-z0-9])'(')/\1/g"|\
		# Remove single quotations that appear after a period
		sed -E "s/(.)'( |\,)/\1\2/g"|\
		# Remove dashes that aren't used to form compound words
		sed -E 's/-( |^)([a-z0-9])/ \2/g'|\
		sed -E 's/( |^)-([a-z0-9])/ \2/g'|\
		sed -E 's/–( |^)([a-z0-9])/ \2/g'|\
		sed -E 's/( |^)–([a-z0-9])/ \2/g'|\
		# Ensure there's a space after a period
		sed -E 's/([a-z0-9])\.([a-z0-9][a-z0-9]+)/\1. \2/g'|\
		# Ensure there's a space after a comma
		sed -E s'/([a-z0-9])\,([a-z0-9]+)/\1, \2/g'|\
		# Ensure there's a space after ¨
		sed -E 's/([a-z0-9])\¨([a-z0-9]+)/\1¨ \2/g'|\
		# Ensure there's a space between colons and double quotations
		sed -E 's/([a-z0-9])\:(")/\1: \2/g'|\
		# Choose the first word when there is a forward slash between words (e.g. her/him)
		sed -E 's/([a-z]+)\/([a-z]+)/\1/g'|\
		# Convert all numerical values to the string NUM
		sed 's/[0-9]\{1,\}/NUM/g'|\
		# Remove special characters
		sed 's/[",;:()¨“”…/\]//g'|\
		# Remove square brackets
		sed 's/[[]//g'|\
		sed 's/[]]//g'|\
		# Remove ellipses
		sed -E 's/\.{2,}/ /g'|\
		# Choose the first punctuation when there are two punctuations next to each other
                sed -E "s/([[:punct:]])([[:punct:]])/\1/g"|\
		# Remove all punctuation
                sed 's/[[:punct:]]//g'|\
		# Convert multiple spaces between words to one space
		tr -s ' ')



	# Check if clean text is non-empty
        if [[ -n "$cleaned_text" ]]; then
	    # Save cleaned text file to output_file
            echo "$cleaned_text" > "${target_folder}/${base_name}"
            echo "Saved to ${target_folder}/${base_name}"
        else
            echo "Changes cannot be made to $file"
        fi
    done
done
