#!/usr/bin/env bash
# ==============================================================================
# Script: 01_run_wordcount_hdfs.sh
# Project: Big Data Analytics — Hadoop HDFS & MapReduce WordCount
# Based on: Cloudera QuickStart Slides 15 to 27
#
# Usage: bash 01_run_wordcount_hdfs.sh
# ==============================================================================

set -euo pipefail

echo "=== [Step 1] Verify Hadoop MapReduce Examples JAR (Slide 15-16) ==="
# Path to the built-in Hadoop MapReduce examples JAR on Cloudera QuickStart
EXAMPLES_JAR="/usr/lib/hadoop-mapreduce/hadoop-mapreduce-examples.jar"

# List available example programs (pi, wordcount, grep, etc.)
hadoop jar "${EXAMPLES_JAR}" || true

echo "=== [Step 2] Download Sample Text Datasets to ~/Downloads (Slide 17-19) ==="
mkdir -p "${HOME}/Downloads"
cd "${HOME}/Downloads"

# Download Peter Norvig's big.txt (Sherlock Holmes + text corpus, ~6.5 MB)
curl -L -o big.txt http://norvig.com/big.txt

# Download Complete Works of William Shakespeare (~5.4 MB)
curl -L -o t8.shakespeare.txt https://ocw.mit.edu/ans7870/6/6.006/s08/lecturenotes/files/t8.shakespeare.txt

ls -lh big.txt t8.shakespeare.txt

echo "=== [Step 3] Copy Input Data from Local FS into HDFS (Slide 22-24) ==="
# Why? MapReduce jobs read input data from HDFS (distributed storage), NOT local disk!
# If big.txt is not in HDFS, Hadoop throws: InvalidInputException: Input path does not exist.

# Remove old HDFS files if re-running so the script is idempotent
hadoop fs -rm -f big.txt big2.txt || true
hadoop fs -rm -r -f out || true

# Copy big.txt from local ~/Downloads into your HDFS home directory (/user/cloudera/)
hadoop fs -copyFromLocal big.txt

# Verify big.txt exists in HDFS
hadoop fs -ls

# Demonstrate other HDFS commands from Slide 24:
# Copy inside HDFS, copy back to local FS, and remove the duplicate
hadoop fs -cp big.txt big2.txt
hadoop fs -copyToLocal big2.txt big2_local.txt
hadoop fs -rm big2.txt
rm -f big2_local.txt

echo "=== [Step 4] Run MapReduce WordCount Job (Slide 25) ==="
# Syntax: hadoop jar <jar_file> wordcount <hdfs_input> <hdfs_output_dir>
# Note: <hdfs_output_dir> ("out") MUST NOT exist before running, or Hadoop fails!
hadoop jar "${EXAMPLES_JAR}" wordcount big.txt out

echo "=== [Step 5] Inspect & Copy Result Back to Local FS (Slide 26) ==="
# List files inside the HDFS output directory (_SUCCESS and part-r-00000)
hadoop fs -ls out

# Copy the reducer output file (part-r-00000) from HDFS back to local disk
rm -f part-r-00000
hadoop fs -copyToLocal out/part-r-00000

# Preview the top 25 word counts
head -n 25 part-r-00000

echo "=== [Complete] Hadoop HDFS + MapReduce WordCount finished cleanly! ==="
