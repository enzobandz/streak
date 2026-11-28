"""Single source of truth for Tuckaway's content catalog.

Run `python3 Catalog/build_catalog.py` to regenerate:
  - Engine/Sources/TuckawayCore/Resources/catalog.json   (engine + app)
  - ArtPipeline/catalog.json                            (art renderer)
  - App/Tuckaway/Resources/Localizable-objects.json     (localisation generator input)

Every collectible kind has exactly one category and one material.
Names are given for the nine launch languages:
en, es, fr, de, pt-BR, ja, ko, zh-Hans, zh-Hant.
Translations were authored for this project and must be reviewed by a
native-speaking localisation vendor before release (see Docs/LOCALIZATION.md).
"""

LANGS = ["en", "es", "fr", "de", "pt-BR", "ja", "ko", "zh-Hans", "zh-Hant"]

# id | en | es | fr | de | pt | ja | ko | zh-Hans | zh-Hant
MATERIALS = """
glass|Glass|Vidrio|Verre|Glas|Vidro|ガラス|유리|玻璃|玻璃
metal|Metal|Metal|Métal|Metall|Metal|金属|금속|金属|金屬
plastic|Plastic|Plástico|Plastique|Kunststoff|Plástico|プラスチック|플라스틱|塑料|塑膠
fabric|Fabric|Tela|Tissu|Stoff|Tecido|布|천|布料|布料
paper|Paper|Papel|Papier|Papier|Papel|紙|종이|纸|紙
wood|Wood|Madera|Bois|Holz|Madeira|木|나무|木头|木頭
ceramic|Ceramic|Cerámica|Céramique|Keramik|Cerâmica|陶器|도자기|陶瓷|陶瓷
packaging|Packaging|Envase|Emballage|Verpackung|Embalagem|パッケージ|포장재|包装|包裝
food|Food|Comida|Nourriture|Essen|Comida|食べ物|음식|食物|食物
rubber|Rubber|Goma|Caoutchouc|Gummi|Borracha|ゴム|고무|橡胶|橡膠
"""

# id | en | es | fr | de | pt | ja | ko | zh-Hans | zh-Hant
CATEGORIES = """
fruit|Fruit|Fruta|Fruits|Obst|Frutas|果物|과일|水果|水果
vegetable|Vegetables|Verduras|Légumes|Gemüse|Legumes|野菜|채소|蔬菜|蔬菜
baked|Baked Goods|Panadería|Viennoiseries|Backwaren|Padaria|パン・焼き菓子|베이커리|烘焙食品|烘焙食品
groceries|Groceries|Comestibles|Épicerie|Lebensmittel|Mercearia|食料品|식료품|食品杂货|食品雜貨
drinkware|Cups & Glasses|Tazas y vasos|Tasses et verres|Tassen & Gläser|Copos e xícaras|カップ・グラス|컵·잔|杯具|杯具
tableware|Tableware|Vajilla|Vaisselle|Geschirr|Louça|食器|식기|餐具|餐具
utensil|Kitchen Tools|Utensilios|Ustensiles|Küchenhelfer|Utensílios|キッチンツール|주방 도구|厨房用具|廚房用具
tops|Tops|Prendas superiores|Hauts|Oberteile|Blusas e camisas|トップス|상의|上衣|上衣
bottoms|Bottoms|Pantalones y faldas|Bas|Hosen & Röcke|Calças e saias|ボトムス|하의|下装|下身
footwear|Footwear|Calzado|Chaussures|Schuhe|Calçados|靴|신발|鞋类|鞋類
accessory|Accessories|Accesorios|Accessoires|Accessoires|Acessórios|小物|액세서리|配饰|配飾
jewelry|Jewelry|Joyería|Bijoux|Schmuck|Joias|アクセサリー（宝飾）|주얼리|首饰|首飾
toy|Toys|Juguetes|Jouets|Spielzeug|Brinquedos|おもちゃ|장난감|玩具|玩具
stationery|Stationery|Papelería|Papeterie|Schreibwaren|Papelaria|文房具|문구|文具|文具
tool|Tools|Herramientas|Outils|Werkzeug|Ferramentas|工具|공구|工具|工具
cosmetic|Makeup|Maquillaje|Maquillage|Make-up|Maquiagem|メイク用品|화장품|化妆品|化妝品
toiletry|Bath Items|Artículos de baño|Salle de bain|Badartikel|Itens de banho|バス用品|욕실용품|洗浴用品|衛浴用品
plant|Plants & Flowers|Plantas y flores|Plantes et fleurs|Pflanzen & Blumen|Plantas e flores|植物・花|식물·꽃|花草|花草
music|Music Gear|Música|Musique|Musik|Música|音楽用品|음악 용품|音乐用品|音樂用品
gaming|Gaming|Videojuegos|Jeux vidéo|Gaming|Games|ゲーム用品|게임 용품|游戏用品|遊戲用品
pet|Pet Supplies|Mascotas|Animaux|Haustierbedarf|Pet shop|ペット用品|반려동물 용품|宠物用品|寵物用品
decor|Home Decor|Decoración|Déco|Deko|Decoração|インテリア雑貨|홈 데코|家居装饰|居家裝飾
reading|Books & Paper|Libros y papel|Livres et papier|Bücher & Papier|Livros e papel|本・紙もの|책·종이|书籍纸品|書籍紙品
sewing|Sewing|Costura|Couture|Nähen|Costura|裁縫道具|바느질 도구|缝纫用品|縫紉用品
holiday|Holiday|Fiestas|Fêtes|Festtage|Festas|ホリデー|홀리데이|节日装饰|節日裝飾
outdoor|Outdoor Gear|Aire libre|Plein air|Outdoor|Ao ar livre|アウトドア用品|아웃도어 용품|户外用品|戶外用品
beach|Beach|Playa|Plage|Strand|Praia|ビーチ|해변|海滩|海灘
art|Art Supplies|Arte|Beaux-arts|Künstlerbedarf|Arte|画材|미술 용품|美术用品|美術用品
tech|Gadgets|Aparatos|Gadgets|Technik|Eletrônicos|ガジェット|전자기기|数码用品|數位用品
travel|Travel|Viaje|Voyage|Reise|Viagem|旅行用品|여행 용품|旅行用品|旅行用品
miniature|Dollhouse|Casa de muñecas|Maison de poupée|Puppenhaus|Casa de bonecas|ドールハウス|인형의 집|娃娃屋|娃娃屋
laundry|Laundry|Lavandería|Linge|Wäsche|Lavanderia|洗濯用品|세탁 용품|洗衣用品|洗衣用品
garden|Garden|Jardín|Jardin|Garten|Jardim|ガーデニング|원예|园艺|園藝
"""

# id | category | material | size(1-3) | en | es | fr | de | pt | ja | ko | zh-Hans | zh-Hant
KINDS = """
apple|fruit|food|1|Apple|Manzana|Pomme|Apfel|Maçã|りんご|사과|苹果|蘋果
banana|fruit|food|2|Banana|Plátano|Banane|Banane|Banana|バナナ|바나나|香蕉|香蕉
orange|fruit|food|1|Orange|Naranja|Orange|Orange|Laranja|オレンジ|오렌지|橙子|柳橙
lemon|fruit|food|1|Lemon|Limón|Citron|Zitrone|Limão-siciliano|レモン|레몬|柠檬|檸檬
pear|fruit|food|1|Pear|Pera|Poire|Birne|Pera|洋なし|배|梨|梨
strawberry|fruit|food|1|Strawberry|Fresa|Fraise|Erdbeere|Morango|いちご|딸기|草莓|草莓
grapes|fruit|food|2|Grapes|Uvas|Raisin|Weintrauben|Uvas|ぶどう|포도|葡萄|葡萄
watermelon_slice|fruit|food|2|Watermelon Slice|Rodaja de sandía|Tranche de pastèque|Melonenscheibe|Fatia de melancia|すいか（一切れ）|수박 조각|西瓜片|西瓜片
cherries|fruit|food|1|Cherries|Cerezas|Cerises|Kirschen|Cerejas|さくらんぼ|체리|樱桃|櫻桃
pineapple|fruit|food|3|Pineapple|Piña|Ananas|Ananas|Abacaxi|パイナップル|파인애플|菠萝|鳳梨
coconut|fruit|food|2|Coconut|Coco|Noix de coco|Kokosnuss|Coco|ココナッツ|코코넛|椰子|椰子
carrot|vegetable|food|2|Carrot|Zanahoria|Carotte|Karotte|Cenoura|にんじん|당근|胡萝卜|紅蘿蔔
tomato|vegetable|food|1|Tomato|Tomate|Tomate|Tomate|Tomate|トマト|토마토|番茄|番茄
broccoli|vegetable|food|2|Broccoli|Brócoli|Brocoli|Brokkoli|Brócolis|ブロッコリー|브로콜리|西兰花|花椰菜
eggplant|vegetable|food|2|Eggplant|Berenjena|Aubergine|Aubergine|Berinjela|なす|가지|茄子|茄子
corn|vegetable|food|2|Corn Cob|Mazorca|Épi de maïs|Maiskolben|Espiga de milho|とうもろこし|옥수수|玉米|玉米
bell_pepper|vegetable|food|1|Bell Pepper|Pimiento|Poivron|Paprika|Pimentão|パプリカ|파프리카|甜椒|甜椒
onion|vegetable|food|1|Onion|Cebolla|Oignon|Zwiebel|Cebola|玉ねぎ|양파|洋葱|洋蔥
mushroom|vegetable|food|1|Mushroom|Champiñón|Champignon|Pilz|Cogumelo|きのこ|버섯|蘑菇|蘑菇
bread_loaf|baked|food|2|Bread Loaf|Hogaza de pan|Miche de pain|Brotlaib|Pão de forma|食パン|식빵|面包|吐司
baguette|baked|food|3|Baguette|Baguette|Baguette|Baguette|Baguete|バゲット|바게트|法棍|法國麵包
croissant|baked|food|2|Croissant|Cruasán|Croissant|Croissant|Croissant|クロワッサン|크루아상|牛角包|可頌
donut|baked|food|1|Donut|Dónut|Beignet|Donut|Rosquinha|ドーナツ|도넛|甜甜圈|甜甜圈
cupcake|baked|food|1|Cupcake|Magdalena|Cupcake|Cupcake|Cupcake|カップケーキ|컵케이크|纸杯蛋糕|杯子蛋糕
cookie|baked|food|1|Cookie|Galleta|Cookie|Keks|Biscoito|クッキー|쿠키|曲奇|餅乾
pretzel|baked|food|1|Pretzel|Pretzel|Bretzel|Brezel|Pretzel|プレッツェル|프레첼|椒盐卷饼|蝴蝶餅
cake_slice|baked|food|1|Cake Slice|Porción de pastel|Part de gâteau|Kuchenstück|Fatia de bolo|ケーキ（一切れ）|케이크 조각|蛋糕切片|蛋糕切片
macaron|baked|food|1|Macaron|Macaron|Macaron|Macaron|Macaron|マカロン|마카롱|马卡龙|馬卡龍
cinnamon_roll|baked|food|1|Cinnamon Roll|Rollo de canela|Roulé à la cannelle|Zimtschnecke|Rolinho de canela|シナモンロール|시나몬 롤|肉桂卷|肉桂捲
muffin|baked|food|1|Muffin|Muffin|Muffin|Muffin|Muffin|マフィン|머핀|松饼|馬芬
pizza_slice|baked|food|2|Pizza Slice|Porción de pizza|Part de pizza|Pizzastück|Fatia de pizza|ピザ（一切れ）|피자 조각|披萨片|披薩片
milk_carton|groceries|packaging|2|Milk Carton|Cartón de leche|Brique de lait|Milchtüte|Caixa de leite|牛乳パック|우유팩|牛奶盒|牛奶盒
cereal_box|groceries|packaging|3|Cereal Box|Caja de cereales|Boîte de céréales|Müslipackung|Caixa de cereal|シリアルの箱|시리얼 상자|麦片盒|穀片盒
cheese_wedge|groceries|food|1|Cheese Wedge|Cuña de queso|Part de fromage|Käseecke|Fatia de queijo|チーズ|치즈 조각|奶酪块|起司塊
egg_carton|groceries|packaging|2|Egg Carton|Huevera|Boîte d'œufs|Eierkarton|Caixa de ovos|卵パック|달걀판|鸡蛋盒|雞蛋盒
soup_can|groceries|metal|1|Soup Can|Lata de sopa|Boîte de soupe|Suppendose|Lata de sopa|スープ缶|수프 캔|汤罐头|湯罐頭
juice_bottle|groceries|plastic|2|Juice Bottle|Botella de zumo|Bouteille de jus|Saftflasche|Garrafa de suco|ジュースのボトル|주스병|果汁瓶|果汁瓶
honey_jar|groceries|glass|1|Honey Jar|Tarro de miel|Pot de miel|Honigglas|Pote de mel|はちみつの瓶|꿀단지|蜂蜜罐|蜂蜜罐
jam_jar|groceries|glass|1|Jam Jar|Tarro de mermelada|Pot de confiture|Marmeladenglas|Pote de geleia|ジャムの瓶|잼 병|果酱瓶|果醬罐
flour_bag|groceries|paper|2|Flour Bag|Bolsa de harina|Sac de farine|Mehltüte|Saco de farinha|小麦粉の袋|밀가루 봉지|面粉袋|麵粉袋
coffee_bag|groceries|packaging|2|Coffee Bean Bag|Bolsa de café|Sachet de café|Kaffeebohnen-Beutel|Pacote de café|コーヒー豆の袋|원두 봉지|咖啡豆袋|咖啡豆袋
tea_box|groceries|packaging|1|Tea Box|Caja de té|Boîte de thé|Teeschachtel|Caixa de chá|紅茶の箱|차 상자|茶叶盒|茶葉盒
cocoa_tin|groceries|metal|1|Cocoa Tin|Lata de cacao|Boîte de cacao|Kakaodose|Lata de chocolate em pó|ココアの缶|코코아 캔|可可罐|可可罐
marshmallow_bag|groceries|packaging|1|Marshmallow Bag|Bolsa de nubes|Sachet de guimauves|Marshmallow-Tüte|Pacote de marshmallow|マシュマロの袋|마시멜로 봉지|棉花糖袋|棉花糖袋
wrapped_chocolate|groceries|packaging|1|Wrapped Chocolate|Bombón envuelto|Chocolat emballé|Eingewickelte Praline|Bombom embrulhado|個包装チョコ|포장 초콜릿|独立包装巧克力|包裝巧克力
mug|drinkware|ceramic|1|Mug|Taza|Mug|Becher|Caneca|マグカップ|머그잔|马克杯|馬克杯
teacup|drinkware|ceramic|1|Teacup|Taza de té|Tasse à thé|Teetasse|Xícara de chá|ティーカップ|찻잔|茶杯|茶杯
espresso_cup|drinkware|ceramic|1|Espresso Cup|Taza de espresso|Tasse à expresso|Espressotasse|Xícara de espresso|エスプレッソカップ|에스프레소 잔|浓缩咖啡杯|濃縮咖啡杯
takeaway_cup|drinkware|paper|1|Takeaway Cup|Vaso para llevar|Gobelet à emporter|To-go-Becher|Copo para viagem|テイクアウトカップ|테이크아웃 컵|外带杯|外帶杯
water_glass|drinkware|glass|1|Water Glass|Vaso de agua|Verre d'eau|Wasserglas|Copo d'água|グラス|물컵|水杯|水杯
latte_glass|drinkware|glass|1|Latte Glass|Vaso de latte|Verre à latte|Latte-Glas|Copo de latte|ラテグラス|라테 잔|拿铁杯|拿鐵杯
enamel_mug|drinkware|metal|1|Enamel Camp Mug|Taza esmaltada|Tasse émaillée|Emaillebecher|Caneca esmaltada|ホーローマグ|법랑 머그|搪瓷杯|琺瑯杯
water_bottle|drinkware|plastic|2|Water Bottle|Botella de agua|Gourde|Trinkflasche|Garrafa de água|水筒|물병|水瓶|水壺
plate|tableware|ceramic|2|Plate|Plato|Assiette|Teller|Prato|皿|접시|盘子|盤子
bowl|tableware|ceramic|2|Bowl|Cuenco|Bol|Schüssel|Tigela|ボウル|그릇|碗|碗
teapot|tableware|ceramic|2|Teapot|Tetera|Théière|Teekanne|Bule|ティーポット|찻주전자|茶壶|茶壺
fork|tableware|metal|2|Fork|Tenedor|Fourchette|Gabel|Garfo|フォーク|포크|叉子|叉子
spoon|tableware|metal|2|Spoon|Cuchara|Cuillère|Löffel|Colher|スプーン|숟가락|勺子|湯匙
salt_shaker|tableware|glass*|1|Salt Shaker|Salero|Salière|Salzstreuer|Saleiro|塩入れ|소금통|盐瓶|鹽罐
napkin|tableware|fabric|1|Folded Napkin|Servilleta doblada|Serviette pliée|Gefaltete Serviette|Guardanapo dobrado|ナプキン|냅킨|餐巾|餐巾
milk_jug|tableware|ceramic|1|Milk Jug|Jarrita de leche|Pot à lait|Milchkännchen|Leiteira|ミルクピッチャー|우유 주전자|奶盅|奶盅
ketchup_bottle|tableware|plastic|2|Ketchup Bottle|Bote de kétchup|Flacon de ketchup|Ketchupflasche|Frasco de ketchup|ケチャップ|케첩 병|番茄酱瓶|番茄醬瓶
chopsticks|tableware|wood|2|Chopsticks|Palillos|Baguettes|Essstäbchen|Hashi|箸|젓가락|筷子|筷子
whisk|utensil|metal|2|Whisk|Batidor|Fouet|Schneebesen|Batedor|泡立て器|거품기|打蛋器|打蛋器
spatula|utensil|plastic*|2|Spatula|Espátula|Spatule|Pfannenwender|Espátula|フライ返し|뒤집개|锅铲|鍋鏟
ladle|utensil|metal|2|Ladle|Cucharón|Louche|Schöpfkelle|Concha de cozinha|おたま|국자|汤勺|湯勺
rolling_pin|utensil|wood|3|Rolling Pin|Rodillo|Rouleau à pâtisserie|Nudelholz|Rolo de massa|めん棒|밀대|擀面杖|擀麵棍
oven_mitt|utensil|fabric|2|Oven Mitt|Manopla de horno|Gant de cuisine|Ofenhandschuh|Luva térmica|鍋つかみ|오븐 장갑|隔热手套|隔熱手套
measuring_cup|utensil|glass|1|Measuring Cup|Taza medidora|Verre doseur|Messbecher|Copo medidor|計量カップ|계량컵|量杯|量杯
wooden_spoon|utensil|wood|2|Wooden Spoon|Cuchara de madera|Cuillère en bois|Kochlöffel|Colher de pau|木べら|나무 주걱|木勺|木湯匙
frying_pan|utensil|metal|3|Frying Pan|Sartén|Poêle|Bratpfanne|Frigideira|フライパン|프라이팬|平底锅|平底鍋
egg|groceries|food|1|Egg|Huevo|Œuf|Ei|Ovo|卵|달걀|鸡蛋|雞蛋
tshirt|tops|fabric|2|T-Shirt|Camiseta|T-shirt|T-Shirt|Camiseta|Tシャツ|티셔츠|T恤|T恤
sweater|tops|fabric|2|Sweater|Jersey|Pull|Pullover|Suéter|セーター|스웨터|毛衣|毛衣
hoodie|tops|fabric|2|Hoodie|Sudadera con capucha|Sweat à capuche|Kapuzenpulli|Moletom com capuz|パーカー|후드티|连帽衫|連帽衫
blouse|tops|fabric|2|Blouse|Blusa|Chemisier|Bluse|Blusa|ブラウス|블라우스|女式衬衫|女用襯衫
folded_shirt|tops|fabric|2|Folded Shirt|Camisa doblada|Chemise pliée|Gefaltetes Hemd|Camisa dobrada|たたんだシャツ|갠 셔츠|叠好的衬衫|摺好的襯衫
jeans|bottoms|fabric|2|Jeans|Vaqueros|Jean|Jeans|Calça jeans|ジーンズ|청바지|牛仔裤|牛仔褲
skirt|bottoms|fabric|2|Skirt|Falda|Jupe|Rock|Saia|スカート|치마|裙子|裙子
shorts|bottoms|fabric|2|Shorts|Pantalón corto|Short|Shorts|Short|ショートパンツ|반바지|短裤|短褲
sneaker|footwear|fabric*|2|Sneaker|Zapatilla|Basket|Sneaker|Tênis|スニーカー|운동화|运动鞋|運動鞋
high_heel|footwear|leather|2|High Heel|Zapato de tacón|Escarpin|High Heel|Salto alto|ハイヒール|하이힐|高跟鞋|高跟鞋
boot|footwear|leather|2|Boot|Bota|Botte|Stiefel|Bota|ブーツ|부츠|靴子|靴子
slipper|footwear|fabric|2|Slipper|Zapatilla de casa|Chausson|Hausschuh|Pantufa|スリッパ|실내화|拖鞋|室內拖鞋
flip_flop|footwear|rubber|2|Flip-Flop|Chancla|Tong|Flip-Flop|Chinelo|ビーチサンダル|쪼리|人字拖|夾腳拖
rain_boot|footwear|rubber|2|Rain Boot|Bota de agua|Botte de pluie|Gummistiefel|Galocha|長ぐつ|장화|雨靴|雨鞋
sock|accessory|fabric|1|Sock|Calcetín|Chaussette|Socke|Meia|靴下|양말|袜子|襪子
necktie|accessory|fabric|2|Necktie|Corbata|Cravate|Krawatte|Gravata|ネクタイ|넥타이|领带|領帶
belt|accessory|leather|2|Belt|Cinturón|Ceinture|Gürtel|Cinto|ベルト|벨트|腰带|皮帶
sunglasses|accessory|plastic|1|Sunglasses|Gafas de sol|Lunettes de soleil|Sonnenbrille|Óculos de sol|サングラス|선글라스|太阳镜|太陽眼鏡
baseball_cap|accessory|fabric|2|Baseball Cap|Gorra|Casquette|Baseballkappe|Boné|キャップ|야구 모자|棒球帽|棒球帽
knit_scarf|accessory|fabric|2|Knit Scarf|Bufanda de punto|Écharpe tricotée|Strickschal|Cachecol de tricô|ニットマフラー|니트 목도리|针织围巾|針織圍巾
handbag|accessory|leather|2|Handbag|Bolso|Sac à main|Handtasche|Bolsa|ハンドバッグ|핸드백|手提包|手提包
sun_hat|accessory|natural|3|Sun Hat|Sombrero de sol|Chapeau de soleil|Sonnenhut|Chapéu de sol|麦わら帽子|밀짚모자|遮阳帽|遮陽帽
mitten|accessory|fabric|1|Mitten|Manopla|Moufle|Fäustling|Luva de inverno|ミトン|벙어리장갑|连指手套|連指手套
hanger|accessory|wood|2|Clothes Hanger|Percha|Cintre|Kleiderbügel|Cabide|ハンガー|옷걸이|衣架|衣架
reading_glasses|accessory|metal*|1|Reading Glasses|Gafas de lectura|Lunettes de lecture|Lesebrille|Óculos de leitura|老眼鏡|돋보기안경|老花镜|老花眼鏡
wristwatch|jewelry|metal*|1|Wristwatch|Reloj de pulsera|Montre|Armbanduhr|Relógio de pulso|腕時計|손목시계|手表|手錶
necklace|jewelry|metal*|1|Pearl Necklace|Collar de perlas|Collier de perles|Perlenkette|Colar de pérolas|真珠のネックレス|진주 목걸이|珍珠项链|珍珠項鍊
ring_box|jewelry|fabric*|1|Ring Box|Estuche de anillo|Écrin à bague|Ringschachtel|Porta-anel|指輪ケース|반지 상자|戒指盒|戒指盒
earrings|jewelry|metal|1|Earrings|Pendientes|Boucles d'oreilles|Ohrringe|Brincos|イヤリング|귀걸이|耳环|耳環
bracelet|jewelry|metal|1|Bangle Bracelet|Brazalete|Bracelet jonc|Armreif|Pulseira|バングル|팔찌|手镯|手鐲
teddy_bear|toy|fabric|2|Teddy Bear|Osito de peluche|Ours en peluche|Teddybär|Ursinho de pelúcia|テディベア|곰 인형|泰迪熊|泰迪熊
rubber_duck|toy|rubber|1|Rubber Duck|Patito de goma|Canard en caoutchouc|Quietscheente|Patinho de borracha|アヒルのおもちゃ|고무 오리|小黄鸭|小黃鴨
toy_car|toy|metal|1|Toy Car|Coche de juguete|Petite voiture|Spielzeugauto|Carrinho|ミニカー|장난감 자동차|玩具车|玩具車
building_block|toy|wood|1|Building Block|Bloque de construcción|Cube de construction|Bauklotz|Bloco de montar|積み木|블록|积木|積木
yo_yo|toy|plastic|1|Yo-Yo|Yoyó|Yo-yo|Jo-Jo|Ioiô|ヨーヨー|요요|溜溜球|溜溜球
toy_robot|toy|metal*|2|Toy Robot|Robot de juguete|Robot jouet|Spielzeugroboter|Robô de brinquedo|ロボットのおもちゃ|장난감 로봇|玩具机器人|玩具機器人
toy_rocket|toy|plastic|2|Toy Rocket|Cohete de juguete|Fusée jouet|Spielzeugrakete|Foguete de brinquedo|おもちゃのロケット|장난감 로켓|玩具火箭|玩具火箭
spinning_top|toy|wood|1|Spinning Top|Peonza|Toupie|Kreisel|Pião|こま|팽이|陀螺|陀螺
toy_train|toy|wood|2|Toy Train|Tren de juguete|Train jouet|Spielzeugzug|Trenzinho|おもちゃの汽車|장난감 기차|玩具火车|玩具火車
kite|toy|fabric*|3|Kite|Cometa|Cerf-volant|Drachen|Pipa|凧|연|风筝|風箏
beach_ball|toy|plastic|2|Beach Ball|Pelota de playa|Ballon de plage|Wasserball|Bola de praia|ビーチボール|비치볼|沙滩球|海灘球
dice|toy|plastic|1|Dice|Dado|Dé|Würfel|Dado|サイコロ|주사위|骰子|骰子
board_game|toy|packaging|3|Board Game Box|Juego de mesa|Jeu de société|Brettspiel|Jogo de tabuleiro|ボードゲーム|보드게임 상자|桌游盒|桌遊盒
pencil|stationery|wood|2|Pencil|Lápiz|Crayon à papier|Bleistift|Lápis|鉛筆|연필|铅笔|鉛筆
ballpoint_pen|stationery|plastic|2|Ballpoint Pen|Bolígrafo|Stylo à bille|Kugelschreiber|Caneta esferográfica|ボールペン|볼펜|圆珠笔|原子筆
stapler|stationery|metal|2|Stapler|Grapadora|Agrafeuse|Hefter|Grampeador|ホッチキス|스테이플러|订书机|釘書機
sticky_notes|stationery|paper|1|Sticky Notes|Notas adhesivas|Notes adhésives|Haftnotizen|Post-its|付箋|포스트잇|便利贴|便利貼
notebook|stationery|paper|2|Notebook|Cuaderno|Carnet|Notizbuch|Caderno|ノート|공책|笔记本|筆記本
scissors|stationery|metal*|2|Scissors|Tijeras|Ciseaux|Schere|Tesoura|はさみ|가위|剪刀|剪刀
tape_dispenser|stationery|plastic|2|Tape Dispenser|Portacelo|Dévidoir de ruban adhésif|Klebebandabroller|Porta-fita adesiva|テープカッター|테이프 커터|胶带座|膠帶台
eraser|stationery|rubber|1|Eraser|Goma de borrar|Gomme|Radiergummi|Borracha|消しゴム|지우개|橡皮|橡皮擦
ruler|stationery|wood|3|Ruler|Regla|Règle|Lineal|Régua|定規|자|尺子|尺
glue_stick|stationery|plastic|1|Glue Stick|Barra de pegamento|Bâton de colle|Klebestift|Cola bastão|スティックのり|딱풀|固体胶|口紅膠
pencil_sharpener|stationery|metal|1|Pencil Sharpener|Sacapuntas|Taille-crayon|Anspitzer|Apontador|鉛筆削り|연필깎이|卷笔刀|削鉛筆器
paper_clip|stationery|metal|1|Paper Clip|Clip|Trombone|Büroklammer|Clipe|クリップ|클립|回形针|迴紋針
calculator|tech|plastic|2|Calculator|Calculadora|Calculatrice|Taschenrechner|Calculadora|電卓|계산기|计算器|計算機
usb_drive|tech|plastic|1|USB Drive|Memoria USB|Clé USB|USB-Stick|Pen drive|USBメモリ|USB 메모리|U盘|隨身碟
headphones|tech|plastic*|2|Headphones|Auriculares|Casque audio|Kopfhörer|Fones de ouvido|ヘッドホン|헤드폰|头戴式耳机|耳罩式耳機
tv_remote|tech|plastic|2|TV Remote|Mando de la tele|Télécommande|Fernbedienung|Controle remoto|テレビのリモコン|TV 리모컨|电视遥控器|電視遙控器
camera|tech|metal*|2|Camera|Cámara|Appareil photo|Kamera|Câmera|カメラ|카메라|相机|相機
alarm_clock|tech|metal*|2|Alarm Clock|Despertador|Réveil|Wecker|Despertador|目覚まし時計|자명종|闹钟|鬧鐘
battery|tech|metal|1|Battery|Pila|Pile|Batterie|Pilha|電池|건전지|电池|電池
computer_mouse|gaming|plastic|1|Computer Mouse|Ratón|Souris|Computermaus|Mouse|マウス|마우스|鼠标|滑鼠
game_controller|gaming|plastic|2|Game Controller|Mando de juego|Manette|Controller|Controle de videogame|ゲームコントローラー|게임 컨트롤러|游戏手柄|遊戲手把
gaming_headset|gaming|plastic*|2|Gaming Headset|Cascos gaming|Casque gaming|Gaming-Headset|Headset gamer|ゲーミングヘッドセット|게이밍 헤드셋|游戏耳麦|電競耳機
game_cartridge|gaming|plastic|1|Game Cartridge|Cartucho de juego|Cartouche de jeu|Spielmodul|Cartucho de jogo|ゲームカセット|게임 팩|游戏卡带|遊戲卡帶
joystick|gaming|plastic*|2|Arcade Joystick|Joystick arcade|Joystick d'arcade|Arcade-Joystick|Joystick de fliperama|アーケードスティック|아케이드 조이스틱|街机摇杆|街機搖桿
arcade_token|gaming|metal|1|Arcade Token|Ficha de arcade|Jeton d'arcade|Spielautomaten-Münze|Ficha de fliperama|ゲームメダル|오락실 코인|游戏币|遊戲代幣
wrench|tool|metal|2|Wrench|Llave inglesa|Clé plate|Schraubenschlüssel|Chave inglesa|スパナ|스패너|扳手|扳手
hammer|tool|metal|2|Hammer|Martillo|Marteau|Hammer|Martelo|金づち|망치|锤子|鐵鎚
screwdriver|tool|metal|2|Screwdriver|Destornillador|Tournevis|Schraubendreher|Chave de fenda|ドライバー|드라이버|螺丝刀|螺絲起子
pliers|tool|metal|2|Pliers|Alicates|Pince|Zange|Alicate|ペンチ|펜치|钳子|鉗子
tape_measure|tool|metal|1|Tape Measure|Cinta métrica|Mètre ruban|Maßband|Trena|メジャー|줄자|卷尺|捲尺
paint_can|tool|metal|2|Paint Can|Lata de pintura|Pot de peinture|Farbeimer|Lata de tinta|ペンキ缶|페인트 통|油漆桶|油漆桶
flashlight|tool|metal|2|Flashlight|Linterna|Lampe torche|Taschenlampe|Lanterna|懐中電灯|손전등|手电筒|手電筒
work_glove|tool|fabric|2|Work Glove|Guante de trabajo|Gant de travail|Arbeitshandschuh|Luva de trabalho|軍手|작업 장갑|劳保手套|工作手套
oil_can|tool|metal|2|Oil Can|Aceitera|Burette d'huile|Ölkanne|Almotolia|油差し|기름통|油壶|油壺
lipstick|cosmetic|metal*|1|Lipstick|Pintalabios|Rouge à lèvres|Lippenstift|Batom|口紅|립스틱|口红|口紅
nail_polish|cosmetic|glass|1|Nail Polish|Esmalte de uñas|Vernis à ongles|Nagellack|Esmalte|マニキュア|매니큐어|指甲油|指甲油
makeup_brush|cosmetic|wood*|2|Makeup Brush|Brocha de maquillaje|Pinceau de maquillage|Make-up-Pinsel|Pincel de maquiagem|メイクブラシ|메이크업 브러시|化妆刷|化妝刷
compact_mirror|cosmetic|metal*|1|Compact Mirror|Espejo de bolsillo|Miroir de poche|Taschenspiegel|Espelho de bolsa|コンパクトミラー|손거울|随身镜|隨身鏡
perfume_bottle|cosmetic|glass|1|Perfume Bottle|Frasco de perfume|Flacon de parfum|Parfümflakon|Frasco de perfume|香水瓶|향수병|香水瓶|香水瓶
mascara|cosmetic|plastic|1|Mascara|Rímel|Mascara|Wimperntusche|Rímel|マスカラ|마스카라|睫毛膏|睫毛膏
eyeshadow_palette|cosmetic|plastic|2|Eyeshadow Palette|Paleta de sombras|Palette de fards|Lidschattenpalette|Paleta de sombras|アイシャドウパレット|아이섀도 팔레트|眼影盘|眼影盤
hair_clip|cosmetic|plastic|1|Hair Claw Clip|Pinza de pelo|Pince à cheveux|Haarklammer|Piranha de cabelo|ヘアクリップ|집게핀|抓夹|鯊魚夾
hairbrush|cosmetic|wood*|2|Hairbrush|Cepillo de pelo|Brosse à cheveux|Haarbürste|Escova de cabelo|ヘアブラシ|헤어브러시|梳子|梳子
toothbrush|toiletry|plastic|2|Toothbrush|Cepillo de dientes|Brosse à dents|Zahnbürste|Escova de dentes|歯ブラシ|칫솔|牙刷|牙刷
toothpaste|toiletry|plastic*|2|Toothpaste|Pasta de dientes|Dentifrice|Zahnpasta|Pasta de dente|歯みがき粉|치약|牙膏|牙膏
soap_bar|toiletry|soap|1|Soap Bar|Pastilla de jabón|Savon|Seifenstück|Sabonete|石けん|비누|肥皂|肥皂
shampoo|toiletry|plastic|2|Shampoo Bottle|Bote de champú|Flacon de shampoing|Shampooflasche|Frasco de xampu|シャンプー|샴푸|洗发水|洗髮精
rolled_towel|toiletry|fabric|2|Rolled Towel|Toalla enrollada|Serviette roulée|Gerolltes Handtuch|Toalha enrolada|丸めたタオル|돌돌 만 수건|卷起的毛巾|捲好的毛巾
bath_sponge|toiletry|plastic*|1|Bath Sponge|Esponja de baño|Éponge de bain|Badeschwamm|Esponja de banho|バススポンジ|목욕 스펀지|沐浴海绵|沐浴海綿
comb|toiletry|plastic|2|Comb|Peine|Peigne|Kamm|Pente|くし|빗|梳子（细齿）|扁梳
hand_mirror|toiletry|glass*|2|Hand Mirror|Espejo de mano|Miroir à main|Handspiegel|Espelho de mão|手鏡|손잡이 거울|手镜|手鏡
bath_bomb|toiletry|soap|1|Bath Bomb|Bomba de baño|Bombe de bain|Badekugel|Bomba de banho|バスボム|배스 밤|沐浴球|沐浴球
soap_pump|toiletry|ceramic|2|Soap Dispenser|Dosificador de jabón|Distributeur de savon|Seifenspender|Saboneteira líquida|ソープディスペンサー|비누 디스펜서|洗手液瓶|洗手乳瓶
rose|plant|natural|2|Rose|Rosa|Rose|Rose|Rosa|バラ|장미|玫瑰|玫瑰
tulip|plant|natural|2|Tulip|Tulipán|Tulipe|Tulpe|Tulipa|チューリップ|튤립|郁金香|鬱金香
sunflower|plant|natural|2|Sunflower|Girasol|Tournesol|Sonnenblume|Girassol|ひまわり|해바라기|向日葵|向日葵
daisy|plant|natural|1|Daisy|Margarita|Marguerite|Gänseblümchen|Margarida|デイジー|데이지|雏菊|雛菊
cactus|plant|ceramic*|2|Potted Cactus|Cactus en maceta|Cactus en pot|Kaktus im Topf|Cacto no vaso|鉢植えのサボテン|화분 선인장|盆栽仙人掌|盆栽仙人掌
succulent|plant|ceramic*|1|Succulent|Suculenta|Plante grasse|Sukkulente|Suculenta|多肉植物|다육식물|多肉植物|多肉植物
potted_fern|plant|ceramic*|2|Potted Fern|Helecho en maceta|Fougère en pot|Farn im Topf|Samambaia no vaso|鉢植えのシダ|화분 고사리|盆栽蕨类|盆栽蕨類
watering_can|garden|metal|3|Watering Can|Regadera|Arrosoir|Gießkanne|Regador|じょうろ|물뿌리개|洒水壶|澆水壺
flower_pot|garden|ceramic|2|Empty Flower Pot|Maceta vacía|Pot de fleurs vide|Leerer Blumentopf|Vaso vazio|空の植木鉢|빈 화분|空花盆|空花盆
seed_packet|garden|paper|1|Seed Packet|Sobre de semillas|Sachet de graines|Samentüte|Pacote de sementes|種の袋|씨앗 봉투|种子袋|種子包
trowel|garden|metal*|2|Garden Trowel|Paleta de jardín|Transplantoir|Pflanzkelle|Pá de jardim|移植ごて|모종삽|小铲子|小鏟子
pruning_shears|garden|metal*|2|Pruning Shears|Tijeras de podar|Sécateur|Gartenschere|Tesoura de poda|剪定ばさみ|전지가위|修枝剪|修枝剪
twine_spool|garden|fabric*|1|Twine Spool|Ovillo de cordel|Bobine de ficelle|Schnurrolle|Rolo de barbante|麻ひも|노끈 타래|麻绳卷|麻繩捲
garden_gnome|garden|ceramic|2|Garden Gnome|Gnomo de jardín|Nain de jardin|Gartenzwerg|Gnomo de jardim|ガーデンノーム|정원 난쟁이|花园小矮人|花園小矮人
plant_label|garden|wood|1|Plant Label|Etiqueta de planta|Étiquette de plante|Pflanzenschild|Etiqueta de planta|植物ラベル|식물 이름표|植物标签|植物標籤
headphones_studio|music|plastic*|2|Studio Headphones|Auriculares de estudio|Casque de studio|Studiokopfhörer|Fones de estúdio|スタジオヘッドホン|스튜디오 헤드폰|录音室耳机|錄音室耳機
microphone|music|metal*|2|Microphone|Micrófono|Microphone|Mikrofon|Microfone|マイク|마이크|麦克风|麥克風
vinyl_record|music|plastic|2|Vinyl Record|Disco de vinilo|Disque vinyle|Schallplatte|Disco de vinil|レコード|LP 레코드|黑胶唱片|黑膠唱片
cassette|music|plastic|1|Cassette Tape|Casete|Cassette audio|Kassette|Fita cassete|カセットテープ|카세트테이프|磁带|錄音帶
guitar_pick|music|plastic|1|Guitar Pick|Púa de guitarra|Médiator|Plektrum|Palheta|ピック|기타 피크|吉他拨片|吉他撥片
drumsticks|music|wood|2|Drumsticks|Baquetas|Baguettes de batterie|Drumsticks|Baquetas|ドラムスティック|드럼 스틱|鼓棒|鼓棒
maracas|music|wood|2|Maracas|Maracas|Maracas|Maracas|Maracas|マラカス|마라카스|沙锤|沙鈴
harmonica|music|metal|1|Harmonica|Armónica|Harmonica|Mundharmonika|Gaita de boca|ハーモニカ|하모니카|口琴|口琴
metronome|music|wood*|2|Metronome|Metrónomo|Métronome|Metronom|Metrônomo|メトロノーム|메트로놈|节拍器|節拍器
sheet_music|music|paper|2|Sheet Music|Partitura|Partition|Notenblatt|Partitura|楽譜|악보|乐谱|樂譜
ukulele|music|wood|3|Ukulele|Ukelele|Ukulélé|Ukulele|Ukulele|ウクレレ|우쿨렐레|尤克里里|烏克麗麗
dog_bone|pet|food|2|Dog Bone Treat|Hueso para perro|Os pour chien|Hundeknochen|Osso de cachorro|犬用ボーン|개 뼈다귀 간식|狗骨头零食|狗骨頭零食
pet_bowl|pet|metal|2|Pet Bowl|Comedero|Gamelle|Futternapf|Tigela de ração|ペット用の食器|반려동물 밥그릇|宠物碗|寵物碗
tennis_ball|pet|rubber*|1|Tennis Ball|Pelota de tenis|Balle de tennis|Tennisball|Bola de tênis|テニスボール|테니스공|网球|網球
pet_collar|pet|leather|1|Pet Collar|Collar de mascota|Collier pour animal|Halsband|Coleira|首輪|목줄 칼라|宠物项圈|寵物項圈
toy_mouse|pet|fabric|1|Cat Toy Mouse|Ratón de juguete para gato|Souris jouet pour chat|Spielmaus|Ratinho de brinquedo|猫用ネズミのおもちゃ|고양이 쥐 장난감|猫玩具老鼠|貓玩具老鼠
fish_food|pet|packaging|1|Fish Food|Comida para peces|Nourriture pour poissons|Fischfutter|Ração para peixes|魚のえさ|물고기 먹이|鱼食|魚飼料
pet_brush|pet|wood*|2|Pet Brush|Cepillo para mascotas|Brosse pour animal|Tierbürste|Escova para pets|ペット用ブラシ|반려동물 브러시|宠物梳|寵物梳
squeaky_toy|pet|rubber|1|Squeaky Toy|Juguete chillón|Jouet couineur|Quietschspielzeug|Brinquedo que apita|鳴るおもちゃ|삑삑이 장난감|发声玩具|發聲玩具
yarn_ball|sewing|fabric|1|Yarn Ball|Ovillo de lana|Pelote de laine|Wollknäuel|Novelo de lã|毛糸玉|털실 뭉치|毛线球|毛線球
knitting_needles|sewing|wood|2|Knitting Needles|Agujas de tejer|Aiguilles à tricoter|Stricknadeln|Agulhas de tricô|編み針|뜨개바늘|织针|棒針
button|sewing|plastic|1|Button|Botón|Bouton|Knopf|Botão|ボタン|단추|纽扣|鈕扣
thimble|sewing|metal|1|Thimble|Dedal|Dé à coudre|Fingerhut|Dedal|指ぬき|골무|顶针|頂針
pin_cushion|sewing|fabric*|1|Pin Cushion|Acerico|Pelote à épingles|Nadelkissen|Alfineteira|針山|바늘꽂이|针插|針插
thread_spool|sewing|wood*|1|Thread Spool|Carrete de hilo|Bobine de fil|Garnrolle|Carretel de linha|糸巻き|실패|线轴|線軸
soft_tape|sewing|fabric*|1|Sewing Tape Measure|Cinta de costura|Mètre de couturière|Schneidermaßband|Fita métrica de costura|裁縫用メジャー|재봉용 줄자|软尺|軟尺
embroidery_hoop|sewing|wood|2|Embroidery Hoop|Bastidor de bordado|Tambour à broder|Stickrahmen|Bastidor de bordado|刺しゅう枠|자수틀|刺绣绷|刺繡框
glue_gun|art|plastic|2|Glue Gun|Pistola de silicona|Pistolet à colle|Heißklebepistole|Pistola de cola quente|グルーガン|글루건|热熔胶枪|熱熔膠槍
paintbrush|art|wood*|2|Paintbrush|Pincel|Pinceau|Pinsel|Pincel|絵筆|붓|画笔|畫筆
paint_tube|art|metal*|1|Paint Tube|Tubo de pintura|Tube de peinture|Farbtube|Bisnaga de tinta|絵の具チューブ|물감 튜브|颜料管|顏料管
artist_palette|art|wood|3|Artist Palette|Paleta de pintor|Palette de peintre|Malpalette|Paleta de pintor|パレット|팔레트|调色板|調色盤
crayon|art|wax|1|Crayon|Cera de colores|Crayon de cire|Wachsmalstift|Giz de cera|クレヨン|크레용|蜡笔|蠟筆
colored_pencil|art|wood|2|Colored Pencil|Lápiz de color|Crayon de couleur|Buntstift|Lápis de cor|色鉛筆|색연필|彩色铅笔|色鉛筆
sketchbook|art|paper|2|Sketchbook|Cuaderno de dibujo|Carnet de croquis|Skizzenbuch|Caderno de desenho|スケッチブック|스케치북|素描本|素描本
spray_paint|art|metal|2|Spray Paint Can|Bote de espray|Bombe de peinture|Sprühdose|Lata de spray|スプレー缶|스프레이 페인트|喷漆罐|噴漆罐
brush_jar|art|glass|2|Brush Water Jar|Bote para pinceles|Pot à pinceaux|Pinselglas|Pote de água para pincéis|筆洗いの瓶|붓 씻는 병|洗笔罐|洗筆罐
clay_block|art|clay|1|Modeling Clay|Plastilina|Pâte à modeler|Knete|Massinha de modelar|ねんど|점토|橡皮泥|黏土
book|reading|paper|2|Hardcover Book|Libro de tapa dura|Livre relié|Gebundenes Buch|Livro de capa dura|ハードカバーの本|양장본|精装书|精裝書
magazine|reading|paper|2|Magazine|Revista|Magazine|Zeitschrift|Revista|雑誌|잡지|杂志|雜誌
bookend|reading|wood*|2|Bookend|Sujetalibros|Serre-livres|Buchstütze|Aparador de livros|ブックエンド|북엔드|书挡|書擋
bookmark|reading|paper|1|Bookmark|Marcapáginas|Marque-page|Lesezeichen|Marcador de página|しおり|책갈피|书签|書籤
globe|reading|plastic*|3|Desk Globe|Globo terráqueo|Globe terrestre|Globus|Globo terrestre|地球儀|지구본|地球仪|地球儀
magnifying_glass|reading|glass*|2|Magnifying Glass|Lupa|Loupe|Lupe|Lupa|虫めがね|돋보기|放大镜|放大鏡
scroll|reading|paper|2|Scroll|Pergamino|Parchemin|Schriftrolle|Pergaminho|巻物|두루마리|卷轴|卷軸
ink_bottle|reading|glass|1|Ink Bottle|Tintero|Encrier|Tintenfass|Tinteiro|インク瓶|잉크병|墨水瓶|墨水瓶
quill|reading|natural|2|Quill Pen|Pluma de ave|Plume d'oie|Federkiel|Pena de escrever|羽根ペン|깃펜|羽毛笔|羽毛筆
postcard|reading|paper|1|Postcard|Postal|Carte postale|Postkarte|Cartão-postal|絵はがき|엽서|明信片|明信片
map|reading|paper|2|Folded Map|Mapa doblado|Carte pliée|Gefaltete Karte|Mapa dobrado|地図|접힌 지도|折叠地图|摺疊地圖
pillow|decor|fabric|3|Bed Pillow|Almohada|Oreiller|Kopfkissen|Travesseiro|まくら|베개|枕头|枕頭
cushion|decor|fabric|2|Throw Cushion|Cojín|Coussin|Zierkissen|Almofada|クッション|쿠션|靠垫|抱枕
folded_blanket|decor|fabric|3|Folded Blanket|Manta doblada|Couverture pliée|Gefaltete Decke|Manta dobrada|たたんだ毛布|갠 담요|叠好的毯子|摺好的毯子
candle|decor|wax|1|Candle|Vela|Bougie|Kerze|Vela|キャンドル|양초|蜡烛|蠟燭
picture_frame|decor|wood*|2|Picture Frame|Marco de fotos|Cadre photo|Bilderrahmen|Porta-retrato|写真立て|액자|相框|相框
vase|decor|ceramic|2|Vase|Jarrón|Vase|Vase|Vaso decorativo|花瓶|꽃병|花瓶|花瓶
coaster|decor|wood*|1|Coaster|Posavasos|Sous-verre|Untersetzer|Porta-copos|コースター|컵받침|杯垫|杯墊
tissue_box|decor|paper|2|Tissue Box|Caja de pañuelos|Boîte de mouchoirs|Taschentuchbox|Caixa de lenços|ティッシュ箱|티슈 상자|纸巾盒|面紙盒
snow_globe|decor|glass*|1|Snow Globe|Bola de nieve|Boule à neige|Schneekugel|Globo de neve|スノードーム|스노볼|雪花水晶球|雪花球
hourglass|decor|glass*|2|Hourglass|Reloj de arena|Sablier|Sanduhr|Ampulheta|砂時計|모래시계|沙漏|沙漏
key_card|travel|plastic|1|Hotel Key Card|Tarjeta de habitación|Carte-clé d'hôtel|Hotel-Schlüsselkarte|Cartão-chave|ホテルのカードキー|호텔 카드키|酒店房卡|飯店房卡
service_bell|travel|metal|1|Service Bell|Timbre de recepción|Sonnette de comptoir|Empfangsklingel|Campainha de balcão|呼び鈴|호출 벨|服务铃|服務鈴
luggage_tag|travel|leather|1|Luggage Tag|Etiqueta de equipaje|Étiquette de bagage|Kofferanhänger|Etiqueta de bagagem|ネームタグ|수하물 태그|行李牌|行李吊牌
door_hanger|travel|paper|2|Door Hanger|Cartel de puerta|Affichette de porte|Türanhänger|Aviso de porta|ドアプレート|문고리 안내판|门挂牌|門把吊牌
passport|travel|paper|1|Passport|Pasaporte|Passeport|Reisepass|Passaporte|パスポート|여권|护照|護照
travel_pillow|travel|fabric|2|Travel Pillow|Almohada de viaje|Coussin de voyage|Nackenkissen|Travesseiro de viagem|ネックピロー|목베개|旅行颈枕|旅行頸枕
mini_toiletry|travel|plastic|1|Travel Toiletry Bottle|Bote de viaje|Flacon de voyage|Reiseflasche|Frasco de viagem|トラベルボトル|여행용 용기|旅行分装瓶|旅行分裝瓶
lantern|outdoor|metal*|2|Camping Lantern|Farol de camping|Lanterne de camping|Campinglaterne|Lampião|ランタン|캠핑 랜턴|露营灯|露營燈
compass|outdoor|metal*|1|Compass|Brújula|Boussole|Kompass|Bússola|方位磁針|나침반|指南针|指南針
canteen|outdoor|metal|2|Canteen|Cantimplora|Gourde militaire|Feldflasche|Cantil|水筒（キャンプ用）|수통|军用水壶|行軍水壺
binoculars|outdoor|metal*|2|Binoculars|Prismáticos|Jumelles|Fernglas|Binóculo|双眼鏡|쌍안경|双筒望远镜|雙筒望遠鏡
pinecone|outdoor|natural|1|Pinecone|Piña de pino|Pomme de pin|Tannenzapfen|Pinha|松ぼっくり|솔방울|松果|松果
matchbox|outdoor|paper|1|Matchbox|Caja de cerillas|Boîte d'allumettes|Streichholzschachtel|Caixa de fósforos|マッチ箱|성냥갑|火柴盒|火柴盒
firewood|outdoor|wood|2|Firewood Log|Leño|Bûche|Holzscheit|Lenha|薪|장작|木柴|木柴
multitool|outdoor|metal|1|Pocket Multitool|Navaja multiusos|Couteau multifonction|Taschenmesser|Canivete multiuso|十徳ナイフ|맥가이버 칼|多功能折刀|多功能折刀
seashell|beach|natural|1|Seashell|Concha|Coquillage|Muschel|Concha|貝がら|조개껍데기|贝壳|貝殼
starfish|beach|natural|1|Starfish|Estrella de mar|Étoile de mer|Seestern|Estrela-do-mar|ヒトデ|불가사리|海星|海星
sunscreen|beach|plastic|2|Sunscreen|Protector solar|Crème solaire|Sonnencreme|Protetor solar|日焼け止め|선크림|防晒霜|防曬乳
sand_bucket|beach|plastic|2|Sand Bucket|Cubo de playa|Seau de plage|Sandeimer|Baldinho de praia|砂遊びバケツ|모래 양동이|沙滩桶|沙灘桶
snorkel_mask|beach|rubber*|2|Snorkel Mask|Gafas de buceo|Masque de plongée|Schnorchelmaske|Máscara de mergulho|シュノーケルマスク|스노클 마스크|浮潜面罩|浮潛面罩
lifebuoy|beach|plastic|3|Lifebuoy|Salvavidas|Bouée de sauvetage|Rettungsring|Boia salva-vidas|浮き輪|구명 튜브|救生圈|救生圈
ornament|holiday|glass|1|Tree Ornament|Bola de árbol|Boule de sapin|Christbaumkugel|Bola de árvore|オーナメント|트리 장식볼|圣诞球|聖誕球
candy_cane|holiday|food|2|Candy Cane|Bastón de caramelo|Sucre d'orge|Zuckerstange|Bengala doce|キャンディケイン|지팡이 사탕|拐杖糖|拐杖糖
gift_box|holiday|packaging|2|Gift Box|Caja de regalo|Paquet cadeau|Geschenkbox|Caixa de presente|プレゼントの箱|선물 상자|礼物盒|禮物盒
star_topper|holiday|metal*|2|Star Tree Topper|Estrella del árbol|Étoile de sapin|Christbaumspitze|Estrela de árvore|ツリーの星|트리 꼭대기 별|树顶星|樹頂星
stocking|holiday|fabric|2|Holiday Stocking|Calcetín navideño|Chaussette de Noël|Weihnachtsstrumpf|Meia natalina|クリスマスの靴下|크리스마스 양말|圣诞袜|聖誕襪
gingerbread|holiday|food|1|Gingerbread Cookie|Galleta de jengibre|Bonhomme en pain d'épice|Lebkuchenmann|Biscoito de gengibre|ジンジャーブレッド|진저브레드 쿠키|姜饼人|薑餅人
jingle_bell|holiday|metal|1|Jingle Bell|Cascabel|Grelot|Schelle|Guizo|鈴|방울|铃铛|鈴鐺
mini_chair|miniature|wood|1|Dollhouse Chair|Silla en miniatura|Chaise miniature|Puppenstuhl|Cadeira em miniatura|ミニチュアの椅子|미니어처 의자|迷你椅子|迷你椅子
mini_bed|miniature|wood|2|Dollhouse Bed|Cama en miniatura|Lit miniature|Puppenbett|Cama em miniatura|ミニチュアのベッド|미니어처 침대|迷你床|迷你床
mini_lamp|miniature|metal*|1|Dollhouse Lamp|Lámpara en miniatura|Lampe miniature|Puppenlampe|Abajur em miniatura|ミニチュアのランプ|미니어처 램프|迷你台灯|迷你檯燈
mini_bathtub|miniature|ceramic|2|Dollhouse Bathtub|Bañera en miniatura|Baignoire miniature|Puppenbadewanne|Banheira em miniatura|ミニチュアのバスタブ|미니어처 욕조|迷你浴缸|迷你浴缸
mini_piano|miniature|wood|2|Dollhouse Piano|Piano en miniatura|Piano miniature|Puppenklavier|Piano em miniatura|ミニチュアのピアノ|미니어처 피아노|迷你钢琴|迷你鋼琴
mini_sofa|miniature|fabric|2|Dollhouse Sofa|Sofá en miniatura|Canapé miniature|Puppensofa|Sofá em miniatura|ミニチュアのソファ|미니어처 소파|迷你沙发|迷你沙發
mini_fridge|miniature|metal*|2|Dollhouse Fridge|Nevera en miniatura|Frigo miniature|Puppenkühlschrank|Geladeira em miniatura|ミニチュアの冷蔵庫|미니어처 냉장고|迷你冰箱|迷你冰箱
detergent|laundry|plastic|2|Laundry Detergent|Detergente|Lessive|Waschmittel|Sabão líquido|洗濯洗剤|세탁 세제|洗衣液|洗衣精
clothespin|laundry|wood|1|Clothespin|Pinza de ropa|Pince à linge|Wäscheklammer|Prendedor de roupa|洗濯ばさみ|빨래집게|晾衣夹|曬衣夾
clothes_iron|laundry|metal*|2|Clothes Iron|Plancha|Fer à repasser|Bügeleisen|Ferro de passar|アイロン|다리미|熨斗|熨斗
lint_roller|laundry|plastic|2|Lint Roller|Rodillo quitapelusas|Rouleau antipeluches|Fusselrolle|Rolo tira-pelos|粘着クリーナー|돌돌이|粘毛器|黏毛滾輪
spray_bottle|laundry|plastic|2|Spray Bottle|Pulverizador|Vaporisateur|Sprühflasche|Borrifador|霧吹き|분무기|喷壶|噴霧瓶
dryer_sheets|laundry|packaging|1|Dryer Sheets Box|Toallitas para secadora|Lingettes de séchage|Trocknertücher|Lenços para secadora|乾燥機シート|건조기 시트|烘衣纸|烘衣紙
"""

# Leather appears as a material for footwear/accessories.
MATERIALS += """leather|Leather|Cuero|Cuir|Leder|Couro|革|가죽|皮革|皮革
natural|Natural|Natural|Naturel|Natur|Natural|自然素材|천연 소재|天然材料|天然材料
wax|Wax|Cera|Cire|Wachs|Cera|ろう|왁스|蜡|蠟
soap|Soap|Jabón|Savon|Seife|Sabão|せっけん|비누|皂|皂
clay|Clay|Arcilla|Argile|Ton|Argila|ねんど|점토|黏土|黏土
"""

# id | en | es | fr | de | pt | ja | ko | zh-Hans | zh-Hant ; kinds ; palette(wall,floor,accent,light) ; tags
ENVIRONMENTS = """
cozy_bedroom|Cozy Bedroom|Dormitorio acogedor|Chambre douillette|Gemütliches Schlafzimmer|Quarto aconchegante|居心地のいい寝室|아늑한 침실|温馨卧室|溫馨臥室;pillow,teddy_bear,alarm_clock,slipper,book,sock,candle,picture_frame,tissue_box,mug,folded_blanket,reading_glasses;#F3D9C7,#C89F7A,#E58F7B,#FFE9C9;home
luxury_kitchen|Luxury Kitchen|Cocina de lujo|Cuisine de luxe|Luxusküche|Cozinha de luxo|高級キッチン|럭셔리 주방|豪华厨房|豪華廚房;mug,plate,bowl,whisk,spatula,ladle,teapot,salt_shaker,oven_mitt,rolling_pin,measuring_cup,egg,wooden_spoon,frying_pan;#E7EFE9,#B9A58F,#4F8A72,#FFF6E4;home,kitchen
modern_bathroom|Modern Bathroom|Baño moderno|Salle de bain moderne|Modernes Bad|Banheiro moderno|モダンなバスルーム|모던 욕실|现代浴室|現代浴室;toothbrush,toothpaste,soap_bar,shampoo,rubber_duck,rolled_towel,bath_sponge,comb,hand_mirror,bath_bomb,soap_pump;#DCEEF2,#E9E4DC,#3E8FA6,#F4FBFF;home
walkin_closet|Walk-in Closet|Vestidor|Dressing|Begehbarer Kleiderschrank|Closet|ウォークインクローゼット|드레스룸|步入式衣帽间|更衣間;tshirt,jeans,sneaker,high_heel,handbag,necktie,belt,sunglasses,baseball_cap,knit_scarf,hanger,boot,sweater,skirt,blouse;#EFE3EC,#D8C3A5,#B76E99,#FFF1F8;home,closet
living_room|Living Room|Sala de estar|Salon|Wohnzimmer|Sala de estar|リビングルーム|거실|客厅|客廳;tv_remote,cushion,succulent,vase,coaster,magazine,candle,board_game,folded_blanket,picture_frame,book,mug;#E9E1D3,#9C7B5B,#C7844B,#FFF0D6;home
home_office|Home Office|Despacho en casa|Bureau à domicile|Homeoffice|Escritório em casa|ホームオフィス|홈 오피스|家庭办公室|居家辦公室;pencil,stapler,sticky_notes,notebook,scissors,tape_dispenser,calculator,usb_drive,eraser,ruler,paper_clip,mug,headphones;#E4E8EC,#A8906F,#5672A8,#F5F8FF;home,work
gaming_room|Gaming Room|Sala gamer|Salle de jeux vidéo|Gaming-Zimmer|Quarto gamer|ゲーム部屋|게임방|游戏房|電競房;game_controller,gaming_headset,computer_mouse,game_cartridge,dice,joystick,arcade_token,toy_robot,water_bottle,usb_drive;#2E2A4A,#3E3760,#7C5CFF,#B9A8FF;home,night
makeup_station|Makeup Station|Tocador de maquillaje|Coiffeuse|Schminktisch|Penteadeira|メイクスペース|화장대|化妆台|化妝台;lipstick,nail_polish,makeup_brush,compact_mirror,perfume_bottle,mascara,eyeshadow_palette,hair_clip,hairbrush,earrings,necklace;#F7E1E4,#E5CFC4,#D9798C,#FFF2F4;home,closet
garage|Garage Workshop|Taller del garaje|Atelier du garage|Garagenwerkstatt|Oficina da garagem|ガレージ|차고 작업실|车库工坊|車庫工作坊;wrench,hammer,screwdriver,pliers,tape_measure,paint_can,flashlight,battery,work_glove,oil_can,spray_paint;#B8BEC4,#7D7468,#E0913A,#EEF1F3;work
grocery_store|Grocery Store|Supermercado|Épicerie|Lebensmittelladen|Mercado|食料品店|식료품점|杂货店|雜貨店;apple,banana,milk_carton,cereal_box,cheese_wedge,bread_loaf,tomato,carrot,egg_carton,soup_can,juice_bottle,orange,broccoli,jam_jar;#F2EBD9,#CBBFA8,#4FA36B,#FFFBEF;shop,food
coffee_shop|Coffee Shop|Cafetería|Café|Café|Cafeteria|カフェ|카페|咖啡馆|咖啡廳;takeaway_cup,croissant,coffee_bag,latte_glass,muffin,milk_jug,cookie,tea_box,teacup,cinnamon_roll;#E8D8C4,#7A5A42,#A0643B,#FFEBD1;shop,food
library|Grand Library|Gran biblioteca|Grande bibliothèque|Große Bibliothek|Grande biblioteca|大図書館|대도서관|大图书馆|大圖書館;book,bookend,reading_glasses,bookmark,globe,magnifying_glass,scroll,ink_bottle,quill,postcard,map,hourglass;#D9C9AE,#6E5038,#8E3B2E,#FFE7BF;public
art_studio|Art Studio|Estudio de arte|Atelier d'artiste|Kunstatelier|Ateliê de arte|アトリエ|미술 작업실|画室|畫室;paintbrush,paint_tube,artist_palette,crayon,colored_pencil,sketchbook,spray_paint,brush_jar,clay_block,glue_gun,eraser;#F4F0E6,#C9B79C,#E7663F,#FFFFFF;work
pet_room|Pet Corner|Rincón de mascotas|Coin des animaux|Haustierecke|Cantinho dos pets|ペットコーナー|반려동물 코너|宠物角|寵物角;dog_bone,pet_bowl,tennis_ball,pet_collar,toy_mouse,fish_food,yarn_ball,pet_brush,squeaky_toy,cushion;#F1E7D0,#B99467,#D0864A,#FFF5DE;home
laundry_room|Laundry Room|Lavadero|Buanderie|Waschküche|Lavanderia|ランドリールーム|세탁실|洗衣房|洗衣間;detergent,clothespin,clothes_iron,lint_roller,spray_bottle,sock,rolled_towel,dryer_sheets,folded_shirt,hanger,bath_sponge,hoodie,shorts;#DDEAF3,#C8C2B8,#4D8FC9,#F6FBFF;home
bakery|Sunny Bakery|Panadería soleada|Boulangerie ensoleillée|Sonnige Bäckerei|Padaria ensolarada|ひだまりベーカリー|햇살 베이커리|阳光面包店|陽光麵包店;baguette,croissant,donut,cupcake,cookie,pretzel,cake_slice,macaron,rolling_pin,flour_bag,cinnamon_roll,bread_loaf;#F6E3C8,#D2A679,#D9824B,#FFF3DD;shop,food
restaurant|Bistro Restaurant|Restaurante bistró|Bistrot|Bistro-Restaurant|Bistrô|ビストロ|비스트로 레스토랑|小酒馆餐厅|小酒館餐廳;plate,fork,spoon,napkin,salt_shaker,ketchup_bottle,candle,water_glass,pizza_slice,chopsticks,bowl,teapot,espresso_cup;#EADBC8,#6F4E37,#B33A3A,#FFE2C2;shop,food
flower_shop|Flower Shop|Floristería|Fleuriste|Blumenladen|Floricultura|お花屋さん|꽃집|花店|花店;rose,tulip,sunflower,daisy,cactus,watering_can,seed_packet,twine_spool,pruning_shears,succulent,potted_fern;#EAF2E3,#BFA98A,#E46D8A,#FFFBF2;shop
beach_house|Beach House|Casa de playa|Maison de plage|Strandhaus|Casa de praia|ビーチハウス|해변 별장|海滨小屋|海濱小屋;seashell,starfish,sunglasses,flip_flop,sunscreen,beach_ball,sand_bucket,sun_hat,snorkel_mask,coconut,lifebuoy,watermelon_slice;#DFF1F1,#E8D5B0,#2FA4B5,#FFFDF3;vacation
hotel_suite|Hotel Suite|Suite de hotel|Suite d'hôtel|Hotelsuite|Suíte de hotel|ホテルのスイート|호텔 스위트룸|酒店套房|飯店套房;key_card,service_bell,luggage_tag,door_hanger,wrapped_chocolate,slipper,mini_toiletry,rolled_towel,travel_pillow,water_glass,soap_bar,ballpoint_pen;#E9E2D6,#8B6F55,#C29B4F,#FFF4E2;vacation
garden_shed|Garden Shed|Cobertizo de jardín|Abri de jardin|Gartenhaus|Galpão do jardim|ガーデン物置|정원 창고|花园小屋|花園小屋;trowel,watering_can,work_glove,seed_packet,flower_pot,pruning_shears,twine_spool,garden_gnome,plant_label,pinecone,rain_boot;#D9E3CF,#8E7556,#6B9A4B,#F7FBEF;outdoor
vacation_home|Mountain Vacation Home|Casa vacacional en la montaña|Chalet de vacances|Ferienhaus in den Bergen|Casa de férias na montanha|山の別荘|산속 휴가 별장|山间度假屋|山中度假屋;camera,passport,map,sunglasses,postcard,travel_pillow,snow_globe,mug,knit_scarf,book,wristwatch;#E6DCCF,#8A6A4E,#3F6E8C,#FFF0DC;vacation
luxury_apartment|Luxury Apartment|Apartamento de lujo|Appartement de luxe|Luxuswohnung|Apartamento de luxo|高級マンション|고급 아파트|豪华公寓|豪華公寓;wristwatch,perfume_bottle,handbag,candle,vase,ring_box,necklace,bracelet,earrings,hourglass,picture_frame,high_heel;#ECE8E1,#5B4A3E,#B08D57,#FFF8EC;home
toy_store|Toy Store|Juguetería|Magasin de jouets|Spielzeugladen|Loja de brinquedos|おもちゃ屋さん|장난감 가게|玩具店|玩具店;teddy_bear,toy_car,building_block,yo_yo,toy_robot,toy_rocket,spinning_top,toy_train,kite,rubber_duck,dice,beach_ball;#FBEBD3,#C9A27A,#E9584B,#FFF7E8;shop
music_studio|Music Studio|Estudio de música|Studio de musique|Musikstudio|Estúdio de música|音楽スタジオ|음악 스튜디오|音乐工作室|音樂工作室;headphones_studio,microphone,vinyl_record,cassette,guitar_pick,drumsticks,maracas,harmonica,metronome,sheet_music,ukulele;#2F3340,#4A3B33,#E2A23B,#FFD9A0;work,night
classroom|School Classroom|Aula escolar|Salle de classe|Klassenzimmer|Sala de aula|学校の教室|학교 교실|学校教室|學校教室;crayon,pencil,eraser,ruler,glue_stick,apple,calculator,globe,pencil_sharpener,notebook,scissors;#E9EFDF,#B48E62,#3D8B5A,#FFFDF0;public
camping_cabin|Camping Cabin|Cabaña de campamento|Cabane de camping|Campinghütte|Cabana de acampamento|キャンプ小屋|캠핑 오두막|露营小木屋|露營小木屋;lantern,compass,marshmallow_bag,canteen,binoculars,pinecone,matchbox,enamel_mug,map,multitool,firewood,flashlight;#C9A982,#6B4B33,#C0562F,#FFDDB0;outdoor
holiday_room|Holiday Living Room|Salón festivo|Salon des fêtes|Festliches Wohnzimmer|Sala de festas|ホリデーリビング|홀리데이 거실|节日客厅|節日客廳;ornament,candy_cane,gift_box,star_topper,stocking,gingerbread,snow_globe,pinecone,jingle_bell,mitten,candle,cocoa_tin;#E6D7C6,#7C5A43,#C23B3B,#FFE6C4;seasonal
craft_workshop|Craft Workshop|Taller de manualidades|Atelier de loisirs créatifs|Bastelwerkstatt|Ateliê de artesanato|クラフト工房|공예 공방|手工作坊|手作工坊;yarn_ball,knitting_needles,button,thimble,pin_cushion,thread_spool,soft_tape,embroidery_hoop,glue_gun,scissors,clay_block;#F2E6DA,#B28A64,#8F5DB8,#FFF6EC;work
dream_dollhouse|Miniature Dream Home|Casa de ensueño en miniatura|Maison de rêve miniature|Miniatur-Traumhaus|Casa dos sonhos em miniatura|ミニチュアの夢の家|미니어처 드림 하우스|迷你梦想之家|迷你夢想之家;mini_chair,mini_bed,mini_lamp,mini_bathtub,mini_piano,mini_sofa,mini_fridge,teddy_bear,picture_frame,building_block,toy_train;#F4E4EE,#C9A98E,#8CB6D9,#FFF6FB;home
farmers_market|Farmers Market|Mercado de agricultores|Marché fermier|Bauernmarkt|Feira livre|ファーマーズマーケット|파머스 마켓|农夫市集|農夫市集;lemon,pear,strawberry,grapes,cherries,pineapple,eggplant,corn,bell_pepper,onion,mushroom,honey_jar,tomato,carrot,apple;#EFF0D8,#A98A5E,#D95F3B,#FFFBE6;shop,food
"""
