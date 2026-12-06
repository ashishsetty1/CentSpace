import sqlite3
from sqlite3 import Error


def openConnection(_dbFile):
    print("++++++++++++++++++++++++++++++++++")
    print("Open database: ", _dbFile)

    conn = None
    try:
        conn = sqlite3.connect(_dbFile)
        print("success")
    except Error as e:
        print(e)

    print("++++++++++++++++++++++++++++++++++")

    return conn


def closeConnection(_conn, _dbFile):
    print("++++++++++++++++++++++++++++++++++")
    print("Close database: ", _dbFile)

    try:
        _conn.close()
        print("success")
    except Error as e:
        print(e)

    print("++++++++++++++++++++++++++++++++++")

def p1():
    return

def p2():
    return
def p3():
    return

def main():
    print("choice 1 \n" \
    "choice 2 \n" \
    "choice 3\n")
    prompt = input("Please select an operation to do: \n")

    if prompt == "1":
        print
    elif prompt == "2":
        print
    elif prompt == "3":
        print
    else:
        print("invalid")

    

    




if __name__ == '__main__':
    main()