import std/[os, strutils, tables, algorithm, sequtils]

if paramCount() != 1:
  quit("Usage: inventory INPUT", 1)

var stock = initTable[string, int]()
try:
  for line in lines(paramStr(1)):
    let fields = line.splitWhitespace()
    if fields.len == 0:
      continue
    if fields.len != 2:
      quit("Invalid record: " & line, 1)
    let quantity = parseInt(fields[1])
    stock[fields[0]] = stock.getOrDefault(fields[0]) + quantity
except CatchableError as err:
  quit(err.msg, 1)

var names = toSeq(stock.keys)
names.sort()
for name in names:
  echo name, ": ", stock[name]
