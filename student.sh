
#!/bin/bash

DATA_FILE="students.txt"

add_student() {
    echo ""
    echo "----- Add New Student -----"

    read -p "Enter Student ID: " id

    if awk -F'|' -v id="$id" '$1 == id {found=1} END {exit !found}' "$DATA_FILE"; then
        echo "Student ID already exists!"
        return
    fi

    read -p "Enter Student Name: " name
    read -p "Enter Department: " department
    read -p "Enter Semester: " semester
    read -p "Enter Phone Number: " phone

    echo "$id|$name|$department|$semester|$phone" >> "$DATA_FILE"

    echo "Student added successfully!"
}


view_students() {
    echo ""
    echo "================ ALL STUDENTS ================"
    echo ""

    if [ ! -s "$DATA_FILE" ]; then
        echo "No student records found."
    else
        printf "%-10s | %-20s | %-22s | %-10s | %-15s\n" \
        "ID" "NAME" "DEPARTMENT" "SEMESTER" "PHONE"

        echo "--------------------------------------------------------------------------------"

        while IFS='|' read -r id name department semester phone
        do
            printf "%-10s | %-20s | %-22s | %-10s | %-15s\n" \
            "$id" "$name" "$department" "$semester" "$phone"
        done < "$DATA_FILE"
    fi

    echo ""
    echo "==============================================="
}

search_student() {
    echo ""
    read -p "Enter Student ID to Search: " id

    record=$(awk -F'|' -v id="$id" '$1 == id' "$DATA_FILE")

    if [ -n "$record" ]; then
        echo "Student Found:"
	printf "%-10s | %-20s | %-22s | %-10s | %-15s\n" \
	"ID" "NAME" "DEPARTMENT" "SEMESTER" "PHONE"
	echo "-------------------------------------------------------------------------------"
        echo "$record" | column -t -s '|'
    else
        echo "Student not found!"
    fi
}

update_student() {
    echo ""
    read -p "Enter Student ID to Update: " id

    record=$(awk -F'|' -v id="$id" '$1 == id' "$DATA_FILE")

    if [ -z "$record" ]; then
        echo "Student not found!"
        return
    fi

    IFS='|' read -r sid name department semester phone <<< "$record"

    echo "Enter new information (press Enter to keep old value):"

    read -p "New Name [$name]: " new_name
    read -p "New Department [$department]: " new_department
    read -p "New Semester [$semester]: " new_semester
    read -p "New Phone [$phone]: " new_phone

    new_name=${new_name:-$name}
    new_department=${new_department:-$department}
    new_semester=${new_semester:-$semester}
    new_phone=${new_phone:-$phone}

    while IFS='|' read -r sid name department semester phone
    do
        if [ "$sid" = "$id" ]; then
            echo "$sid|$new_name|$new_department|$new_semester|$new_phone"
        else
            echo "$sid|$name|$department|$semester|$phone"
        fi
    done < "$DATA_FILE" > temp.txt

    mv temp.txt "$DATA_FILE"

    echo "Student updated successfully!"
}

delete_student() {
    echo ""
    read -p "Enter Student ID to Delete: " id

    record=$(awk -F'|' -v id="$id" '$1 == id' "$DATA_FILE")

    if [ -z "$record" ]; then
        echo "Student not found!"
        return
    fi

    awk -F'|' -v id="$id" '$1 != id' "$DATA_FILE" > temp.txt
    mv temp.txt "$DATA_FILE"

    echo "Student deleted successfully!"
}

count_students() {
    total=$(awk 'END {print NR}' "$DATA_FILE")
    echo "Total Students: $total"
}

while true
do
    echo ""
    echo "===================================="
    echo "     STUDENT MANAGEMENT SYSTEM"
    echo "===================================="
    echo "1. Add New Student"
    echo "2. View All Students"
    echo "3. Search Student"
    echo "4. Update Student"
    echo "5. Delete Student"
    echo "6. Total Students"
    echo "7. Exit"
    echo "===================================="
    echo "===========Made By ME================"

    read -p "Enter your choice: " choice

    case $choice in
        1) add_student ;;
        2) view_students ;;
        3) search_student ;;
        4) update_student ;;
        5) delete_student ;;
        6) count_students ;;
        7)
            echo "Thank you for using Student Management System!"
            break
            ;;
        *)
            echo "Invalid choice! Please try again."
            ;;
    esac
done
