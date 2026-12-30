#!/usr/bin/env python3
"""
توليد data.json لتطبيق المنهل من مجلدات الدروس.

هيكل المجلدات:
  دروس/
    العقيدة/
      واجبات المتحتمات/
        source.txt      (مطلوب) الرابط الأساسي لمجلد الكتاب على الإنترنت
        author.txt      (اختياري) اسم الشيخ
        01 - الدرس الأول.mp3
        02 - الدرس الثاني.mp3

الاستخدام:
  python3 make_data.py "دروس" -o data.json
  python3 make_data.py "دروس" -o data.json --check   (يتحقق أن الروابط تعمل)
"""
import argparse
import json
import os
import re
import sys
import urllib.request
from urllib.parse import quote

ORDER = ['العقيدة', 'الفقه', 'الحديث', 'التاريخ', 'التفسير', 'المحاضرات']
AUDIO_EXT = ('.mp3', '.m4a', '.ogg', '.aac', '.wav')


def read_text(path):
    if os.path.isfile(path):
        with open(path, encoding='utf-8') as f:
            return f.read().strip()
    return ''


def natural_key(s):
    return [int(t) if t.isdigit() else t.lower() for t in re.split(r'(\d+)', s)]


def subdirs(path):
    return sorted(
        [d for d in os.listdir(path)
         if os.path.isdir(os.path.join(path, d)) and not d.startswith('.')],
        key=natural_key,
    )


def clean_title(filename):
    stem = os.path.splitext(filename)[0]
    cleaned = re.sub(r'^\s*\d+\s*[-._)]\s*', '', stem).strip()
    return cleaned or stem


def build(root):
    warnings = []
    on_disk = subdirs(root)
    names = ORDER + [c for c in on_disk if c not in ORDER]
    categories = []
    for cname in names:
        books = []
        cpath = os.path.join(root, cname)
        if os.path.isdir(cpath):
            for bname in subdirs(cpath):
                bpath = os.path.join(cpath, bname)
                files = sorted(
                    [f for f in os.listdir(bpath) if f.lower().endswith(AUDIO_EXT)],
                    key=natural_key,
                )
                if not files:
                    warnings.append(f'لا توجد ملفات صوتية في: {cname} / {bname}')
                    continue
                base = read_text(os.path.join(bpath, 'source.txt'))
                if not base:
                    warnings.append(f'ناقص source.txt في: {cname} / {bname}')
                    continue
                if not base.endswith('/'):
                    base += '/'
                books.append({
                    'title': bname,
                    'author': read_text(os.path.join(bpath, 'author.txt')),
                    'lessons': [
                        {'title': clean_title(f), 'url': base + quote(f)} for f in files
                    ],
                })
        categories.append({'name': cname, 'books': books})
    return {'categories': categories}, warnings


def check_urls(data):
    bad = []
    for c in data['categories']:
        for b in c['books']:
            for l in b['lessons']:
                try:
                    req = urllib.request.Request(l['url'], method='HEAD')
                    with urllib.request.urlopen(req, timeout=20) as r:
                        if r.status != 200:
                            bad.append((l['url'], r.status))
                except Exception as e:
                    bad.append((l['url'], str(e)))
    return bad


def main():
    p = argparse.ArgumentParser(description='توليد data.json لتطبيق المنهل')
    p.add_argument('root', help='مجلد الدروس الرئيسي')
    p.add_argument('-o', '--output', default='data.json')
    p.add_argument('--check', action='store_true', help='التحقق من عمل الروابط')
    args = p.parse_args()

    if not os.path.isdir(args.root):
        sys.exit(f'المجلد غير موجود: {args.root}')

    data, warnings = build(args.root)
    for w in warnings:
        print('تنبيه:', w)

    books = sum(len(c['books']) for c in data['categories'])
    lessons = sum(len(b['lessons']) for c in data['categories'] for b in c['books'])
    with open(args.output, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f'تم إنشاء {args.output}: {books} كتاب، {lessons} درس')

    if args.check:
        print('جارٍ التحقق من الروابط...')
        bad = check_urls(data)
        if bad:
            for url, err in bad:
                print('رابط لا يعمل:', url, '->', err)
            sys.exit(1)
        print('كل الروابط تعمل ✅')


if __name__ == '__main__':
    main()
