while true
do
  echo "1. Add"
  echo "2. Subtract"
  echo "3. Multiply"
  echo "4. Divide"
  echo "5. Quit"

  read -p "Enter your choice: " choice

  case $choice in
    1)   read -p "Enter number 1: " Number1
         read -p "Enter number 2: " Number2
         echo Answer=$(( $Number1 + $Number2 )) ;;
    2)   read -p "Enter number 1: " Number1
         read -p "Enter number 2: " Number2
         echo Answer=$(( $Number1 - $Number2 )) ;;
    3)   read -p "Enter number 1: " Number1
         read -p "Enter number 2: " Number2
         echo Answer=$(( $Number1 * $Number2 )) ;;
    4)   read -p "Enter number 1: " Number1
         read -p "Enter number 2: " Number2
         echo Answer=$(( $Number1 / $Number2 )) ;;
    5) break ;;
    esac

done