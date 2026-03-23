#!/bin/sh

t=$(date +%s)
function print_time() {
	tt=$(date +%s)
	ttt=$(($tt-$t))
	printf "[%03d] " $ttt
}

DIR=/tmp/webp-to-mp4/$t

inputfile="$1"
outputfile="${2:-output.mp4}"
logfile="$DIR/run.log"
if [ $3 ]; then
	logfile="webp-to-mp4-$t.log"
fi

if [ ! -f "$inputfile" ]; then
	print_time
	echo "File $inputfile not found"
	exit
fi

if [ -f "$outputfile" ]; then
	while true; do
		read -p "File $outputfile already exists. Overwrite? (y|n) " yn
		case $yn in
			[Yy]* ) rm "$outputfile"; echo "Removed file"; break;;
			[Nn]* ) echo "Exiting"; exit;;
			* ) echo "Please answer yes or no.";;
		esac
	done
fi

DIR=/tmp/webp-to-mp4/$t
if [ -d "$DIR" ]; then
	print_time
	echo "Deleting workdir $DIR"
	rm -r $DIR
fi

print_time
echo "Creating workdir $DIR"
mkdir -p $DIR

print_time
echo "Extracting frames"
magick "$inputfile" -coalesce $DIR/frame_%04d.png >> $logfile 2>&1

print_time
echo "Converting to mp4"
ffmpeg -y -framerate 30 -i $DIR/frame_%04d.png -c:v libx264 -pix_fmt yuv420p $outputfile >> "$logfile" 2>&1

print_time
echo "Removing temp files"
rm -r $DIR

print_time
echo "Conversion finished"
