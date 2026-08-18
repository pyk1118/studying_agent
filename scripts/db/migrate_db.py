"""
数据库迁移脚本 - 为课件记录表 (tb_courseware_record) 添加 animation_file 字段。

配置统一从 app.config.settings 读取（会自动加载项目根目录的 .env），
不在代码中出现任何明文数据库口令。
"""
import os
import sys

# 将项目根目录加入 sys.path，便于导入 app 包
ROOT_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, ROOT_DIR)

try:
    from app.config.settings import MYSQL_CONFIG
except Exception:
    # 兜底：未提供 .env 时回退到本地默认配置
    MYSQL_CONFIG = {
        "host": os.environ.get("MYSQL_HOST", "localhost"),
        "port": int(os.environ.get("MYSQL_PORT", "3306")),
        "user": os.environ.get("MYSQL_USER", "root"),
        "password": os.environ.get("MYSQL_PASSWORD", ""),
        "database": os.environ.get("MYSQL_DATABASE", "huixuexi"),
        "charset": "utf8mb4",
    }


def migrate():
    import pymysql

    conn = pymysql.connect(
        host=MYSQL_CONFIG["host"],
        port=MYSQL_CONFIG["port"],
        user=MYSQL_CONFIG["user"],
        password=MYSQL_CONFIG["password"],
        database=MYSQL_CONFIG["database"],
        charset=MYSQL_CONFIG["charset"],
    )
    cursor = conn.cursor()
    try:
        sql = (
            "ALTER TABLE tb_courseware_record "
            "ADD COLUMN animation_file VARCHAR(500) AFTER animation_html"
        )
        cursor.execute(sql)
        conn.commit()
        print("✅ 已添加 animation_file 字段")
    except Exception as e:
        print(f"⚠️ 迁移跳过或失败（字段可能已存在）: {e}")
    finally:
        cursor.close()
        conn.close()


if __name__ == "__main__":
    migrate()
