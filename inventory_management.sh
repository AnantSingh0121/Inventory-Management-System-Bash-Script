#!/bin/bash

INVENTORY_FILE="inventory.txt"
BACKUP_FILE="inventory_backup.txt"
touch "$INVENTORY_FILE"
functionadditem(){
  read -p "EnterItemID:" id
  read -p "EnterItemName:" name
  while true; do
    read -p "EnterQuantity:" qty
    if [[ "$qty" =~ ^[0-9]+$ ]]; then break
    else echo "Please enter a valid number!"
    fi
  done
  while true; do
    read -p "EnterPrice:" price
    if [[ "$price" =~ ^[0-9]+([.][0-9]+)?$ ]]; then break
    else echo "Please enter a valid price!"
    fi
  done

  echo "$id,$name,$qty,$price" >> "$INVENTORY_FILE"
  echo "ItemAdded!"
}

functionviewinventory(){
  if [ ! -s "$INVENTORY_FILE" ]; then
    echo "InventoryEmpty!"
  else
    echo "ID,Name,Quantity,Price"
    while IFS=, read -r id name qty price; do
      [ -z "$id" ] && continue  
      echo "$id,$name,$qty,$price"
    done < "$INVENTORY_FILE"
  fi
}


functionupdateitem(){
  read -p "EnterItemIDtoUpdate:" id
  if grep -q "^$id," "$INVENTORY_FILE"; then
    read -p "EnterNewName:" name

    while true; do
      read -p "EnterNewQuantity:" qty
      if [[ "$qty" =~ ^[0-9]+$ ]]; then break; else echo "Enter valid number!"; fi
    done

    while true; do
      read -p "EnterNewPrice:" price
      if [[ "$price" =~ ^[0-9]+([.][0-9]+)?$ ]]; then break; else echo "Enter valid price!"; fi
    done

    grep -v "^$id," "$INVENTORY_FILE" > temp.txt
    echo "$id,$name,$qty,$price" >> temp.txt
    mv temp.txt "$INVENTORY_FILE"
    echo "ItemUpdated!"
  else
    echo "ItemNotFound!"
  fi
}

functiondeleteitem(){
  read -p "EnterItemIDtoDelete:" id
  if grep -q "^$id," "$INVENTORY_FILE"; then
    grep -v "^$id," "$INVENTORY_FILE" > temp.txt
    mv temp.txt "$INVENTORY_FILE"
    echo "ItemDeleted!"
  else
    echo "ItemNotFound!"
  fi
}

functionsearchitem(){
  read -p "EnterItemIDtoSearch:" id
  if grep -q "^$id," "$INVENTORY_FILE"; then
    grep "^$id," "$INVENTORY_FILE"
  else
    echo "ItemNotFound!"
  fi
}

functioncalculatetotalvalue(){
  total=0
  while IFS=, read -r id name qty price; do
    total=$(echo "$total + $qty * $price" | bc)
  done < "$INVENTORY_FILE"
  echo "TotalInventoryValue:$total"
}

functionlowstockalerts(){
  threshold=5
  while IFS=, read -r id name qty price; do
    if [ "$qty" -le "$threshold" ]; then
      echo "LowStockAlert:$id,$name,$qty"
    fi
  done < "$INVENTORY_FILE"
}

functionsortinventory(){
  echo "SortBy:1-ID 2-Name 3-Quantity 4-Price"
  read -p "ChooseOption:" opt
  case $opt in
    1) sort -t, -k1 "$INVENTORY_FILE";;
    2) sort -t, -k2 "$INVENTORY_FILE";;
    3) sort -t, -k3 -n "$INVENTORY_FILE";;
    4) sort -t, -k4 -n "$INVENTORY_FILE";;
    *) echo "InvalidOption";;
  esac
}

functionbackupinventory(){
  cp "$INVENTORY_FILE" "$BACKUP_FILE"
  echo "BackupCreated!"
}

functionrestoreinventory(){
  if [ -f "$BACKUP_FILE" ]; then
    cp "$BACKUP_FILE" "$INVENTORY_FILE"
    echo "InventoryRestored!"
  else
    echo "NoBackupFound!"
  fi
}

functionclearinventory(){
  > "$INVENTORY_FILE"
  echo "InventoryCleared!"
}

functionimportcsv(){
  read -p "EnterCSVFilePath:" path
  if [ -f "$path" ]; then
    cat "$path" >> "$INVENTORY_FILE"
    echo "CSVImported!"
  else
    echo "FileNotFound!"
  fi
}

functionexportcsv(){
  read -p "EnterExportFilePath:" path
  cp "$INVENTORY_FILE" "$path"
  echo "CSVExported!"
}

function menu(){
  while true; do
    echo "1:AddItem"
    echo "2:ViewInventory"
    echo "3:UpdateItem"
    echo "4:DeleteItem"
    echo "5:SearchItem"
    echo "6:CalculateTotalValue"
    echo "7:LowStockAlerts"
    echo "8:SortInventory"
    echo "9:BackupInventory"
    echo "10:RestoreInventory"
    echo "11:ClearInventory"
    echo "12:ImportCSV"
    echo "13:ExportCSV"
    echo "14:Exit"
    read -p "ChooseOption:" choice
    case $choice in
      1) functionadditem;;
      2) functionviewinventory;;
      3) functionupdateitem;;
      4) functiondeleteitem;;
      5) functionsearchitem;;
      6) functioncalculatetotalvalue;;
      7) functionlowstockalerts;;
      8) functionsortinventory;;
      9) functionbackupinventory;;
      10) functionrestoreinventory;;
      11) functionclearinventory;;
      12) functionimportcsv;;
      13) functionexportcsv;;
      14) echo "Exiting..."; exit 0;;
      *) echo "InvalidOption";;
    esac
  done
}

menu
