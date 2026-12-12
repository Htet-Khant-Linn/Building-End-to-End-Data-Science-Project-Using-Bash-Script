#!/bin/bash

set -e
set -o pipefail

# S1: Create project dir
echo "Creating Project Directory..."

mkdir -p student_dashboard
cd student_dashboard

echo "Current Directory:"
pwd


# S2: Check whether uv is already installed
export PATH="$HOME/.local/bin:$PATH"

if ! command -v curl &> /dev/null; then
        sudo apt update
        sudo apt install -y curl
fi

if command -v uv &> /dev/null; then
	echo "uv is already installed"
	uv --version
else
	echo "Installing uv..."
	
	curl -LsSf https://astral.sh/uv/install.sh | sh
	source "$HOME/.local/bin/env"
	
	uv --version
fi

# The dashboard can run without the logo.
if [ ! -s parami.jpg ]; then
    echo "Downloading Parami logo..."
    if curl -fsSL --max-time 15 "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTM13qws5zaf7VdzKpby3NVx6FNufc57hQrPT5CDGulfxBpg_lz83hBo5E&s=10" -o parami.tmp; then
        mv parami.tmp parami.jpg
    else
        echo "Logo unavailable. Continuing without it."
    fi
fi

# S3: Create virtual environment
if [ -d .venv ]; then
	echo "Virtual environment already exists"
else
	echo "Creating the virtual environment..."
	uv venv
	echo "Successfully created new virtual environment..."
fi

# S4: Activate the virtual environment
echo "Activating the virtual environment..."
source .venv/bin/activate
python --version

# S5: Install required Python Libraries
echo "Installing Python Libraries..."
uv pip install pandas streamlit pillow

# S6: Generate Python Application
echo "Creating Python Application..."

cat > app.py << 'EOF'
import pandas as pd
import streamlit as st

# creating sample dataset
data = {
    "Student": ["Aung", "Su", "Min", "May", "Htet"],
    "Math": [85, 90, 78, 88, 95],
    "English": [80, 85, 75, 92, 88],
    "Science": [90, 88, 82, 85, 93]
}

# create DataFrame
df = pd.DataFrame(data)

# Save CSV file
df.to_csv("students.csv", index=False)

# Read CSV file
df = pd.read_csv("students.csv")

df["Average"] = df[["Math", "English", "Science"]].mean(axis=1).round(2)

# Create SideBar
with st.sidebar:
    from PIL import Image
    try:
        with Image.open("parami.jpg") as logo:
            st.image(logo.copy())
    except OSError:
        st.write("Parami University")

    st.subheader("Student Information")

    st.markdown(
        "**Student Name:** "
        "[Htet Khant Linn](https://htet-khant-linn.github.io/my-portfolio/)"
    )

    st.markdown("**Student ID:** PIUS20230064")
    st.markdown("**Course:** CS 301 - Operating Systems and Networks")
    st.markdown("**Project:** Building End-to-End Data Science Project Using Bash Script")
    st.markdown("[View Project on GitHub](https://github.com/Htet-Khant-Linn/Building-End-to-End-Data-Science-Project-Using-Bash-Script)")

# Dashboard title
st.title("Student Performance Dashboard")
st.write("This dashboard displays student academic performance.")

# Display the Student Data
st.subheader("Student Scores")

st.dataframe(df)

# Display  Average Score Chart
st.subheader("Average Score by Student")

st.bar_chart(df.set_index("Student")["Average"])

EOF

# S7: Launch Streamlit Application
echo "Python application created successfully"
echo "Launching Streamlit application..."

streamlit run app.py
