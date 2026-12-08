-- Text by locale code (LOC.GetLocaleCode()); en is the fallback.
-- Every language has the same number of lines in each list.
-- Descriptions are Klei's own translation of the vanilla text, with the burst added.
local S = {
    en = {
        -- Vanilla's Lunar Swindler text, with the burst added the way Shadow
        -- Harvester's text describes its splash.
        LUNAR_DESC = "The Cryptic Founder will reward your curiosity by showing you power from wearing a Brightshade Helm or Brightshade Armor. Souls waiting to be freed in a Soul Echo will absorb incoming damage and burst out at close enemies, and expire the timer.",
        -- Wortox, when a blocked hit's burst damages something.
        QUIPS = {
            "You struck at me? Now struck you'll be!",
            "A swindle, a swap, and down you drop!",
            "Hyuyu! The moon hits back!",
            "Return to sender, with lunar splendor!",
            "Mine to take, yours to break!",
        },
        -- When Shadow Harvester spends a Soul Echo: one of these five, said by
        -- Wortox (SHADOW_QUIPS) or by the Shadow Reaper (SCYTHE).
        SHADOW_QUIPS = {
            "One soul to spend, and many to end!",
            "Hyuyu! Two for the price of one!",
            "Snip, snap, the shadows clap!",
        },
        SCYTHE = {
            "Ssssspend the soul, ssssspread the pain!",
            "Ssssslice them all, {mortal}!",
        },
    },
    pt = {
        LUNAR_DESC = "O Fundador Enigmático recompensará sua curiosidade mostrando a você o poder de usar o Capacete de Sombraclara ou a Armadura de Sombraclara. As almas que estiverem esperando para serem libertadas em um Eco da Alma absorverão o dano sofrido e explodirão contra inimigos próximos, fazendo o cronômetro ser zerado.",
        QUIPS = {
            "Bateu em mim? Pois toma assim!",
            "Uma troca, uma trapaça, e o golpe volta de graça!",
            "Huehue! A lua revida!",
            "Volta pro remetente, com brilho reluzente!",
            "O ganho é meu, o estrago é seu!",
        },
        SHADOW_QUIPS = {
            "Uma alma eu gasto, e a todos arrasto!",
            "Huehue! Dois pelo preço de um!",
            "Corta e recorta, a sombra não se importa!",
        },
        SCYTHE = {
            "Gasssste a alma, esssspalhe a dor!",
            "Corte todosssss, {mortal}!",
        },
    },
    es = {
        LUNAR_DESC = "El fundador críptico premiará tu curiosidad mostrándote el poder de llevar un casco de sombrabrillante o una armadura de sombrabrillante. Las almas que esperan a ser liberadas en un eco del alma absorben el daño recibido, estallan contra los enemigos cercanos y hacen que se acabe el temporizador.",
        QUIPS = {
            "¿Me pegaste a mí? ¡Pues toma, así!",
            "Un engaño, un cambio, ¡y te llevas el daño!",
            "¡Ji, ji! ¡La luna devuelve el golpe!",
            "¡Devuelto al remitente, con brillo reluciente!",
            "¡Para mí la ganancia, para ti la desgracia!",
        },
        SHADOW_QUIPS = {
            "¡Un alma gastada, y la horda segada!",
            "¡Ji, ji! ¡Dos por el precio de uno!",
            "¡Zis, zas, y no se levantan más!",
        },
        SCYTHE = {
            "¡Gasssta el alma, essssparce el dolor!",
            "¡Córtalosss a todosss, {mortal}!",
        },
    },
    zh = {
        LUNAR_DESC = "神秘创始人会向你展示戴上亮茄头盔或亮茄盔甲的力量，来奖励你的好奇心。在灵魂回声中等待释放的灵魂会吸收袭来的伤害、向附近的敌人迸发，并使计时器失效。",
        QUIPS = {
            "你敢动手，我就还手！",
            "偷梁换柱，叫你认输！",
            "哼！月亮也来回敬！",
            "原物奉还，月光灿灿！",
            "好处归我，苦头归你！",
        },
        SHADOW_QUIPS = {
            "一魂之价，一片倒下！",
            "哼！买一送一！",
            "咔嚓咔嚓，暗影开花！",
        },
        SCYTHE = {
            "花掉灵魂，xxxxx散播痛苦！",
            "把他们全都xxxxx砍了，{mortal}！",
        },
    },
    zht = {
        LUNAR_DESC = "神秘創始人會向你展示戴上亮茄頭盔或亮茄盔甲的力量，來獎勵你的好奇心。在靈魂回聲中等待釋放的靈魂會吸收襲來的傷害、向附近的敵人迸發，並使計時器失效。",
        QUIPS = {
            "你敢動手，我就還手！",
            "偷樑換柱，叫你認輸！",
            "哼！月亮也來回敬！",
            "原物奉還，月光燦燦！",
            "好處歸我，苦頭歸你！",
        },
        SHADOW_QUIPS = {
            "一魂之價，一片倒下！",
            "哼！買一送一！",
            "咔嚓咔嚓，暗影開花！",
        },
        SCYTHE = {
            "花掉靈魂，xxxxx散播痛苦！",
            "把他們全都xxxxx砍了，{mortal}！",
        },
    },
    ru = {
        LUNAR_DESC = "Таинственный изобретатель вознаградит ваше любопытство и наделит вас могуществом при ношении мракосветного шлема или брони. Души, ждущие освобождения, пока звучит эхо души, поглотят наносимый вам урон и обрушатся на врагов поблизости, но таймер обнулится.",
        QUIPS = {
            "Ударил меня? Получай от меня!",
            "Обманул, подменил и врага повалил!",
            "Хо-хо! Луна даёт сдачи!",
            "Верну отправителю с лунным сиянием!",
            "Мне достался барыш, а тебе только шиш!",
        },
        SHADOW_QUIPS = {
            "Душа одна, а жатва полна!",
            "Хо-хо! Два по цене одного!",
            "Один чик, и враг поник!",
        },
        SCYTHE = {
            "Трать душу, с-с-сей боль!",
            "Режь их вс-с-сех, {mortal}!",
        },
    },
}

S.mex = S.es   -- Latin American Spanish
S.zhr = S.zh   -- Simplified Chinese (WeGame/Rail build)

return S
