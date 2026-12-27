import re,json,sys
V=re.compile('[ăâđêôơưĂÂĐÊÔƠƯàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵÀẢÃÁẠẰẲẴẮẶẦẨẪẤẬÈẺẼÉẸỀỂỄẾỆÌỈĨÍỊÒỎÕÓỌỒỔỖỐỘỜỞỠỚỢÙỦŨÚỤỪỬỮỨỰỲỶỸÝỴ]')
S=re.compile(r'--\[(=*)\[.*?\]\1\]|--[^\n]*|"(?:\\[\s\S]|[^"\\\n])*"|\'(?:\\[\s\S]|[^\'\\\n])*\'|\[(=*)\[.*?\]\2\]',re.S)
def scan(t):
    i=t.index('	local viDict = {'); j=t.index('ui.Tr = function(text)')
    for m in S.finditer(t):
        s=m.group()
        if s.startswith('--') or i<=m.start()<j: continue
        yield m.start(),m.end(),s
