// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appSettings => '设置';

  @override
  String get appOk => '确定';

  @override
  String get appCancel => '取消';

  @override
  String get appSave => '保存';

  @override
  String get appDelete => '删除';

  @override
  String get appClose => '关闭';

  @override
  String get appRetry => '重试';

  @override
  String get appSelect => '选择';

  @override
  String get drawerChats => '对话';

  @override
  String get chatPromptLabel => '提示词';

  @override
  String get chatCopy => '复制';

  @override
  String get chatCopied => '已复制到剪贴板';

  @override
  String get codeWrapLines => '自动换行';

  @override
  String get codeScrollLines => '横向滚动';

  @override
  String get chatSelectText => '选择文本';

  @override
  String get chatRegenerate => '重新生成';

  @override
  String get chatEdit => '编辑';

  @override
  String get chatEditMessage => '编辑消息';

  @override
  String get chatDeleteMessageTitle => '删除这条消息？';

  @override
  String get chatActionUndoable => '此操作无法撤销。';

  @override
  String get chatThought => '思考过程';

  @override
  String get chatPhotoPermissionTitle => '相册权限被拒绝';

  @override
  String get chatPhotoPermissionBody => '请在系统设置中允许访问相册。';

  @override
  String get modelSelectTitle => '选择模型';

  @override
  String get modelChangeTitle => '更换模型';

  @override
  String get modelNoneFound => '未找到任何模型。';

  @override
  String get modelFetchError => '获取模型列表时出错。\n请检查 API 地址后重试。';

  @override
  String get modelSearchHint => '搜索模型';

  @override
  String get modelRefresh => '刷新模型列表';

  @override
  String get modelAddManually => '手动添加';

  @override
  String get modelDiscoveryUnsupported => '该 API 不支持自动获取模型，请手动输入模型名。';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'API 地址';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get apiKeyHint => '以 Bearer 令牌发送。若接口不需要鉴权可留空。';

  @override
  String get apiKeyShow => '显示密钥';

  @override
  String get apiKeyHide => '隐藏密钥';

  @override
  String get apiKeyClear => '清除密钥';

  @override
  String get apiAddressRequired => '请填写 API 地址。';

  @override
  String get apiAddressInvalid => 'API 地址无效。格式：https://<host>[/v1]';

  @override
  String get apiAddressHttpsRequired => 'API 地址必须使用 HTTPS，不允许明文 http://。';

  @override
  String get apiTestConnection => '测试连接';

  @override
  String get apiTestSuccess => '连接成功。';

  @override
  String get apiModelManualEntry => '手动输入模型名';

  @override
  String get apiModelManualHint => '例如 gpt-4o-mini';

  @override
  String get themesTitle => '主题';

  @override
  String get themesCurrent => '当前使用的主题';

  @override
  String get themeRed => '红色';

  @override
  String get themeBlue => '蓝色';

  @override
  String get themePurple => '紫色';

  @override
  String get themeOrange => '橙色';

  @override
  String get themeGreen => '绿色';

  @override
  String get themeGrey => '灰色';

  @override
  String get themeCustom => '自定义';

  @override
  String get languageTitle => '语言';

  @override
  String get languageSystemDefault => '跟随系统';

  @override
  String get languageEnglish => '英语';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageFrench => '法语';

  @override
  String get languagePortuguese => '葡萄牙语';

  @override
  String get languageIndonesian => '印度尼西亚语';

  @override
  String get languageTurkish => '土耳其语';

  @override
  String get errorNetworkLost => '网络连接已断开。请检查 API 地址或网络连接。';

  @override
  String get errorTimeout => '请求超时，请检查 API 地址或稍后重试。';

  @override
  String get errorNetworkUnreachable => '无法连接到该 API，请检查地址与网络连接。';

  @override
  String get errorTls => 'TLS 握手失败，请检查 API 地址及其证书。';

  @override
  String get errorInvalidResponse => '接口返回了无法解析的内容。';

  @override
  String get errorGeneric => '出了点问题。';

  @override
  String get httpError400 => '请求无效，请检查 API 地址与请求参数。';

  @override
  String get httpError401 => '未授权，请检查 API Key。';

  @override
  String get httpError403 => '没有访问权限，该 API Key 无权执行此请求。';

  @override
  String get httpError404 => '未找到，请检查 API 地址与接口路径。';

  @override
  String get httpError408 => '请求超时，请重试。';

  @override
  String get httpError429 => '请求过于频繁，请稍后重试。';

  @override
  String get httpError500 => '接口内部错误，服务端出现问题。';

  @override
  String get httpError502 => '网关错误，接口或代理可能存在问题。';

  @override
  String get httpError503 => '服务暂时不可用，接口暂时不可用。';

  @override
  String get httpError504 => '网关超时，接口响应过慢。';

  @override
  String get httpErrorOther => '接口返回了错误。';

  @override
  String get preset01Title => '头脑风暴创意';

  @override
  String get preset01Subtitle => '激发创造力，破解难题';

  @override
  String get preset01Prompt => '能否帮我构思 10 个聚焦于可再生能源与科技的初创公司创新点子？';

  @override
  String get preset02Title => '规划一次旅行';

  @override
  String get preset02Subtitle => '附详细行程与推荐';

  @override
  String get preset02Prompt => '我想规划一次为期 5 天的法国巴黎之旅，包括必去景点、餐厅以及交通建议。';

  @override
  String get preset03Title => '学习一项新技能';

  @override
  String get preset03Subtitle => '提供结构化的分步计划';

  @override
  String get preset03Prompt => '请帮我制定一个 3 个月的零基础数字绘画学习计划。';

  @override
  String get preset04Title => '写一个故事';

  @override
  String get preset04Subtitle => '用生动的细节打动读者';

  @override
  String get preset04Prompt => '创作一个短篇科幻故事，描绘一个由 AI 掌管日常生活各个方面的世界。';

  @override
  String get preset05Title => '设计健身计划';

  @override
  String get preset05Subtitle => '高效达成健身目标';

  @override
  String get preset05Prompt => '我想要一份 4 周的增肌与耐力训练计划，请包含动作、组数以及休息日。';

  @override
  String get preset06Title => '烹饪一道特别的菜';

  @override
  String get preset06Subtitle => '配方简单，步骤清晰';

  @override
  String get preset06Prompt => '请给我一份自制千层面的详细食谱，包含全部食材和烹饪步骤。';

  @override
  String get preset07Title => '解释一个概念';

  @override
  String get preset07Subtitle => '用通俗易懂的方式';

  @override
  String get preset07Prompt => '请像给 10 岁小孩讲道理那样，解释一下区块链技术的概念。';

  @override
  String get preset08Title => '解决一个问题';

  @override
  String get preset08Subtitle => '给出实用可执行的建议';

  @override
  String get preset08Prompt => '我总是拖延症发作，能否给我一些克服拖延、提高效率的策略？';

  @override
  String get preset09Title => '准备一场面试';

  @override
  String get preset09Subtitle => '附常见问题与技巧';

  @override
  String get preset09Prompt => '请帮我准备软件工程面试，包括可能出现的编程题和行为面试题。';

  @override
  String get preset10Title => '改进写作';

  @override
  String get preset10Subtitle => '用技巧打磨文本';

  @override
  String get preset10Prompt => '我给教授写的一封邮件草稿，能帮我润色一下语气和表达吗？';

  @override
  String get preset11Title => '了解一个主题';

  @override
  String get preset11Subtitle => '清晰而精炼的信息';

  @override
  String get preset11Prompt => '请带我了解人工智能的基础知识，以及它在日常生活中的应用。';

  @override
  String get preset12Title => '生成一张表格';

  @override
  String get preset12Subtitle => '让信息井井有条';

  @override
  String get preset12Prompt =>
      '请做一张三款智能手机的对比表：iPhone 15、Samsung Galaxy S23 和 Google Pixel 8。表格需包含功能、价格和续航三列。';

  @override
  String get preset13Title => '制定饮食计划';

  @override
  String get preset13Subtitle => '贴合特定饮食需求';

  @override
  String get preset13Prompt => '我需要一份 5 天的纯素饮食计划，包含早餐、午餐和晚餐，请做到营养均衡且易于准备。';

  @override
  String get preset14Title => '寻找灵感';

  @override
  String get preset14Subtitle => '突破创作瓶颈';

  @override
  String get preset14Prompt => '请给我 5 个关于可持续生活和环保习惯的博客文章创意。';

  @override
  String get preset15Title => '分析数据';

  @override
  String get preset15Subtitle => '提炼洞察与趋势';

  @override
  String get preset15Prompt => '根据以下月度销售数据，请帮我找出趋势并提出改进建议。';

  @override
  String get preset16Title => '写一首诗';

  @override
  String get preset16Subtitle => '捕捉情感与深度';

  @override
  String get preset16Prompt => '写一首关于在意外之处邂逅爱情的浪漫诗歌。';

  @override
  String get preset17Title => '生成一个清单';

  @override
  String get preset17Subtitle => '与某个主题相关的条目';

  @override
  String get preset17Prompt => '请给我 10 本有助于提升公众演讲能力的书。';

  @override
  String get preset18Title => '撰写一篇演讲稿';

  @override
  String get preset18Subtitle => '用于特别场合';

  @override
  String get preset18Prompt => '请帮我为我最好朋友的新婚典礼写一篇真挚的致辞，包含回忆与祝福。';

  @override
  String get preset19Title => '制定一份预算';

  @override
  String get preset19Subtitle => '有效地管理开支';

  @override
  String get preset19Prompt => '我每月收入 3000 美元。请帮我做一个涵盖储蓄、房租、杂货和娱乐的月度预算。';

  @override
  String get preset20Title => '学习一门语言';

  @override
  String get preset20Subtitle => '从基础短语与技巧开始';

  @override
  String get preset20Prompt => '请教我 10 个在西班牙旅行必备的西班牙语常用语。';

  @override
  String get preset21Title => '策划一场活动';

  @override
  String get preset21Subtitle => '包含所有必要细节';

  @override
  String get preset21Prompt => '我想为伴侣策划一场惊喜生日派对。能否帮我做一份计划，包含主题、地点和活动安排？';

  @override
  String get preset22Title => '写一封求职信';

  @override
  String get preset22Subtitle => '突出你的优势';

  @override
  String get preset22Prompt => '请帮我写一封软件工程岗位的求职信，突出我的编程能力和项目经验。';

  @override
  String get preset23Title => '列一份活动清单';

  @override
  String get preset23Subtitle => '适合尝试的有趣活动';

  @override
  String get preset23Prompt => '请推荐 10 项适合一群朋友在城里周末一起做的有趣活动。';

  @override
  String get preset24Title => '总结一本书';

  @override
  String get preset24Subtitle => '提炼要点与收获';

  @override
  String get preset24Prompt => '请总结詹姆斯·克利尔《原子习惯》一书，重点说明其核心原则。';

  @override
  String get preset25Title => '规划一个花园';

  @override
  String get preset25Subtitle => '含布局与植物建议';

  @override
  String get preset25Prompt => '我有一个小院子，能否帮我规划一个花园布局，并推荐适合新手的植物？';

  @override
  String get preset26Title => '写一篇评测';

  @override
  String get preset26Subtitle => '给出清晰而诚实的反馈';

  @override
  String get preset26Prompt => '请帮我为最新的漫威电影写一篇评测，既要优点，也要指出可改进之处。';

  @override
  String get preset27Title => '解开一个谜题';

  @override
  String get preset27Subtitle => '考验你的解题能力';

  @override
  String get preset27Prompt => '能帮我解一下这个数独吗？这是当前的盘面：[请提供盘面]。';

  @override
  String get preset28Title => '获取旅行贴士';

  @override
  String get preset28Subtitle => '针对某个目的地';

  @override
  String get preset28Prompt => '我下个月要去意大利罗马。能否给我一些旅行建议，包括当地习俗和交通？';

  @override
  String get preset29Title => '发现隐藏好去处';

  @override
  String get preset29Subtitle => '探索别具一格的目的地';

  @override
  String get preset29Prompt => '请推荐东京 5 个游客常常错过的小众景点，并说明它们值得一去的原因。';

  @override
  String get preset30Title => '制定学习计划表';

  @override
  String get preset30Subtitle => '高效备考';

  @override
  String get preset30Prompt => '请帮我为即将到来的生物考试制定一份 2 周的学习计划，涵盖重点内容并安排休息。';

  @override
  String get preset31Title => '理解一个过程';

  @override
  String get preset31Subtitle => '分步骤讲解';

  @override
  String get preset31Prompt => '请用简单明了的方式，分步骤讲解植物的光合作用过程。';

  @override
  String get preset32Title => '提高工作效率';

  @override
  String get preset32Subtitle => '给出可落地的策略';

  @override
  String get preset32Prompt => '有哪些有效的时间管理方法，可以让你在工作、学习与个人生活之间取得平衡？';

  @override
  String get preset33Title => '获取人际关系建议';

  @override
  String get preset33Subtitle => '有效应对难题';

  @override
  String get preset33Prompt => '我和朋友之间产生了误会。我该怎样与他沟通、化解问题并重建信任？';

  @override
  String get preset34Title => '探索职业方向';

  @override
  String get preset34Subtitle => '与你的技能和兴趣相符';

  @override
  String get preset34Prompt => '我擅长平面设计，也热爱讲故事。我适合哪些职业方向？';

  @override
  String get preset35Title => '生成行李清单';

  @override
  String get preset35Subtitle => '贴合你的出行目的地';

  @override
  String get preset35Prompt => '我打算冬天去冰岛旅行 10 天。我应该带些什么才能舒适且有备无患？';

  @override
  String get preset36Title => '获取礼物灵感';

  @override
  String get preset36Subtitle => '适合任何场合';

  @override
  String get preset36Prompt => '我在为 10 岁、热爱科学和谜题的外甥找生日礼物，能给我一些点子吗？';

  @override
  String get preset37Title => '制作冥想引导';

  @override
  String get preset37Subtitle => '用于放松与正念';

  @override
  String get preset37Prompt => '请提供一段 10 分钟的引导式冥想脚本，帮助减压并提升专注力。';

  @override
  String get preset38Title => '了解一个趣闻';

  @override
  String get preset38Subtitle => '用来逗乐和吸引他人';

  @override
  String get preset38Prompt => '给我讲一个关于太空探索的有趣又出人意料的冷知识。';

  @override
  String get preset39Title => '举办知识问答之夜';

  @override
  String get preset39Subtitle => '配上引人入胜的题目';

  @override
  String get preset39Prompt => '请出 10 道关于世界历史的趣味问答题，用于游戏之夜。';

  @override
  String get preset40Title => '规划一次省钱旅行';

  @override
  String get preset40Subtitle => '体验不打折';

  @override
  String get preset40Prompt => '预算 500 美元的情况下，我该怎么规划一次为期 3 天的纽约之旅？请包含活动与餐饮选择。';

  @override
  String get preset41Title => '写一封感谢信';

  @override
  String get preset41Subtitle => '真诚表达谢意';

  @override
  String get preset41Prompt => '请帮我起草一封感谢邮件，感谢导师在我实习期间的指导。';

  @override
  String get preset42Title => '辟谣一个迷思';

  @override
  String get preset42Subtitle => '用准确的信息';

  @override
  String get preset42Prompt => '掰手指关节真的会导致关节炎吗？请给出有证据支持的信息。';

  @override
  String get preset43Title => '策划一个创意项目';

  @override
  String get preset43Subtitle => '从构想到执行';

  @override
  String get preset43Prompt => '我想开始拍摄一组记录城市日常生活的摄影作品。能帮我规划这个项目吗？';

  @override
  String get preset44Title => '了解著名地标';

  @override
  String get preset44Subtitle => '及其历史意义';

  @override
  String get preset44Prompt => '请讲讲埃菲尔铁塔建造背后的故事，以及它为何成为标志。';

  @override
  String get preset45Title => '获得健身动力';

  @override
  String get preset45Subtitle => '达成你的健身目标';

  @override
  String get preset45Prompt => '我一直难以坚持锻炼。能给我一些激励建议，以及一套简单的训练安排帮我重回正轨吗？';

  @override
  String get preset46Title => '写一份职位描述';

  @override
  String get preset46Subtitle => '面向团队的新岗位';

  @override
  String get preset46Prompt => '请起草一份初级 Web 开发工程师的职位描述，重点说明所需技能与岗位职责。';

  @override
  String get preset47Title => '生成愿望清单';

  @override
  String get preset47Subtitle => '留给难忘的体验';

  @override
  String get preset47Prompt => '请帮我列一份包含 20 项独特体验的清单，在我 40 岁前逐一完成。';

  @override
  String get preset48Title => '设计一份菜单';

  @override
  String get preset48Subtitle => '用于即将到来的晚宴';

  @override
  String get preset48Prompt => '能否推荐一份三道菜的晚宴菜单，包含前菜、主菜与甜点？';

  @override
  String get preset49Title => '写一封说服信';

  @override
  String get preset49Subtitle => '有效传达你的主张';

  @override
  String get preset49Prompt => '请帮我写一封给当地议会的信，倡议改善我们所在区域的公共交通服务。';

  @override
  String get preset50Title => '探索神话与传说';

  @override
  String get preset50Subtitle => '来自世界各地';

  @override
  String get preset50Prompt => '请分享一个源自日本民间传说的著名神话或传说，并说明其文化意义。';

  @override
  String get preset51Title => '举办主题派对';

  @override
  String get preset51Subtitle => '配上创意点子与细节';

  @override
  String get preset51Prompt => '我想办一场「咆哮的二十年代」主题派对。能否建议布置、服装和活动？';

  @override
  String get preset52Title => '写一份商业提案';

  @override
  String get preset52Subtitle => '吸引投资人';

  @override
  String get preset52Prompt => '请为一款帮助人们追踪并减少碳足迹的新应用撰写一份商业提案。';

  @override
  String get preset53Title => '策划一场公益活动';

  @override
  String get preset53Subtitle => '为某项事业筹款';

  @override
  String get preset53Prompt => '我想组织一场本地公益跑，为动物收容所筹款。能否给我一份详细计划？';

  @override
  String get preset54Title => '教授一项生活技能';

  @override
  String get preset54Subtitle => '用容易跟学的方式';

  @override
  String get preset54Prompt => '请一步步讲解如何打领带，就像教初学者一样。';

  @override
  String get preset55Title => '编一个睡前故事';

  @override
  String get preset55Subtitle => '让孩子开心又安心';

  @override
  String get preset55Prompt => '写一个简短的睡前故事：一棵会实现森林动物愿望的神奇大树。';

  @override
  String get preset56Title => '策划一次惊喜约会';

  @override
  String get preset56Subtitle => '带着浪漫的创意';

  @override
  String get preset56Prompt => '请为我和伴侣这个周末推荐一个既别致又实惠的约会点子。';

  @override
  String get chatThinkingIndicator => '思考中';

  @override
  String get chatTitleGenerating => '正在生成标题...';

  @override
  String get errorChatNotFound => '未找到该对话。';
}
