import urllib.request
urls = [
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_roof_painted.mp3',
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_walls_painted.mp3',
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_door_painted.mp3',
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_window_prompt.mp3',
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_completed.mp3',
    'https://d1j8pd2ge8nx7w.cloudfront.net/assets/audio/themes/avurudu_prep_paint_start.mp3'
]
with open('cdn_output.txt', 'w', encoding='utf-8') as f:
    for url in urls:
        try:
            req = urllib.request.Request(url, method='HEAD')
            with urllib.request.urlopen(req) as resp:
                f.write(f'{url}: {resp.status} - Content-Length: {resp.getheader("Content-Length")}\n')
        except Exception as e:
            f.write(f'{url}: Failed - {e}\n')
print("DONE WRITING")
