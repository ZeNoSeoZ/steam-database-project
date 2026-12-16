import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

def get_connection():
    return psycopg2.connect(
        host="localhost",
        port = 5432,
        dbname = "SteamDB",
        user = "postgres",
        password=os.getenv("DB_PASSWORD")
    )

def show_games():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("select title, price, category from Games order by title;")
    rows = cur.fetchall()
    for row in rows:
        print(row)

    cur.close()
    conn.close()

def show_my_category():
    category = input("Kateqoriya (Action, RPG, Sandbox): ")
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("select title, price, rating from Games where category ilike %s order by title;", (category,))
    rows = cur.fetchall()
    if len(rows) == 0:
        print("Bu kateqoriyada oyun tapılmadı.")
    else:
        for row in rows:
            print(row)

    cur.close()
    conn.close()

def show_library():
    username = input("Oyunçunun adı: ")
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(
        """select title, hours_played, last_played, installed
        from Library as l
        join Players as p on p.id = l.player_id
        join Games as g on g.id = l.game_id
        where username ilike %s
        order by hours_played desc;
        """, (username,)
    )
    rows = cur.fetchall()

    if len(rows) == 0:
        print("Bu oyunçu tapılmadı və ya kitabxanası boşdur.")
    else:
        for row in rows:
            print(row)

    cur.close()
    conn.close()

def menu():
    while True:
        print("\n=== Steam Menu ===")
        print("1 - Bütün oyunlar")
        print("2 - Kateqoriyaya görə oyunlar")
        print("3 - Oyunçunun kitabxanası")
        print("0 - Çıxış")

        choice = input("Seçimin: ")

        if choice == "1":
            show_games()

        elif choice == "2":
            show_my_category()

        elif choice == "3":
            show_library()

        elif choice == "0":
            print("Qırıl.")
            break

        else:
            print("Yanlış seçim, yenidən yoxla.")

menu()