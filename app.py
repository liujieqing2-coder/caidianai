from flask import Flask, render_template, request, jsonify
import sqlite3
import os
import datetime

app = Flask(__name__)
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(BASE_DIR, 'competition.db')
TEMPLATE_FOLDER = os.path.join(BASE_DIR, 'templates')

app = Flask(__name__, template_folder=TEMPLATE_FOLDER)

def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/api/submit', methods=['POST'])
def submit():
    data = request.get_json()
    required_fields = ['projectName', 'category', 'leader']
    for field in required_fields:
        if field not in data:
            return jsonify({'success': False, 'message': f'缺少必要字段: {field}'}), 400

    leader = data.get('leader', {})
    if not leader.get('name') or not leader.get('dept'):
        return jsonify({'success': False, 'message': '请填写完整的队长信息'}), 400

    try:
        conn = get_db()
        cursor = conn.cursor()

        cursor.execute('''
            INSERT INTO registrations (project_name, category, leader_name, leader_dept, pain_point)
            VALUES (?, ?, ?, ?, ?)
        ''', (
            data['projectName'],
            data['category'],
            leader['name'],
            leader['dept'],
            data.get('painPoint', '')
        ))
        reg_id = cursor.lastrowid

        members = data.get('members', [])
        if isinstance(members, list):
            for i, member in enumerate(members):
                if isinstance(member, dict) and (member.get('name') or member.get('dept')):
                    cursor.execute('''
                        INSERT INTO team_members (registration_id, member_name, member_dept, sort_order)
                        VALUES (?, ?, ?, ?)
                    ''', (reg_id, member.get('name', ''), member.get('dept', ''), i+1))

        conn.commit()
        conn.close()

        return jsonify({'success': True, 'message': '报名提交成功！我们将尽快与您联系'})
    except Exception as e:
        return jsonify({'success': False, 'message': f'提交失败: {str(e)}'}), 500

@app.route('/api/stats', methods=['GET'])
def stats():
    try:
        conn = get_db()
        cursor = conn.cursor()
        cursor.execute('SELECT COUNT(*) FROM registrations')
        total = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM registrations WHERE category='产品研发'")
        cat1 = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM registrations WHERE category='营销服务'")
        cat2 = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM registrations WHERE category='运营管理'")
        cat3 = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM registrations WHERE category='技术创新'")
        cat4 = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM registrations WHERE category='用户体验'")
        cat5 = cursor.fetchone()[0]
        conn.close()
        return jsonify({
            'success': True,
            'data': {
                'total': total,
                'categories': {
                    '产品研发': cat1,
                    '营销服务': cat2,
                    '运营管理': cat3,
                    '技术创新': cat4,
                    '用户体验': cat5
                }
            }
        })
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)
