import Foundation

enum BuiltInData {
    static let topics: [VocabTopic] = [
        VocabTopic(id: "greetings", title: "Chào hỏi & Giao tiếp", subtitle: "Làm quen, lịch sự hằng ngày", icon: "hand.wave.fill", colorName: "blue"),
        VocabTopic(id: "food", title: "Ăn uống & Nhà hàng", subtitle: "Gọi món, đồ uống, hương vị", icon: "fork.knife", colorName: "orange"),
        VocabTopic(id: "shopping", title: "Mua sắm & Giá cả", subtitle: "Hỏi giá, thanh toán, kích cỡ", icon: "bag.fill", colorName: "pink"),
        VocabTopic(id: "travel", title: "Đi lại & Hỏi đường", subtitle: "Di chuyển, chỉ đường, du lịch", icon: "map.fill", colorName: "teal"),
        VocabTopic(id: "daily", title: "Đời sống & Gia đình", subtitle: "Sinh hoạt, người thân, nhà cửa", icon: "house.fill", colorName: "green"),
        VocabTopic(id: "work", title: "Công việc cơ bản", subtitle: "Văn phòng, lịch hẹn, trao đổi", icon: "briefcase.fill", colorName: "indigo"),
        VocabTopic(id: "time", title: "Thời gian & Thời tiết", subtitle: "Giờ giấc, ngày tháng, khí hậu", icon: "sun.max.fill", colorName: "yellow"),
        VocabTopic(id: "health", title: "Sức khỏe & Cảm xúc", subtitle: "Trạng thái cơ thể, tâm trạng", icon: "heart.fill", colorName: "red")
    ]

    static let words: [VocabWord] = [
        // 1. Greetings & Communication
        VocabWord(id: "w_001", english: "Hello", partOfSpeech: "interj.", ipa: "/həˈloʊ/", vietnamese: "Xin chào", exampleEn: "Hello! Nice to meet you.", exampleVi: "Xin chào! Rất vui được gặp bạn.", topicId: "greetings"),
        VocabWord(id: "w_002", english: "Excuse me", partOfSpeech: "phrase", ipa: "/ɪkˈskjuːz miː/", vietnamese: "Xin lỗi (để hỏi/nhờ)", exampleEn: "Excuse me, where is the restroom?", exampleVi: "Xin lỗi, nhà vệ sinh ở đâu ạ?", topicId: "greetings"),
        VocabWord(id: "w_003", english: "Thank you", partOfSpeech: "phrase", ipa: "/ˈθæŋk juː/", vietnamese: "Cảm ơn bạn", exampleEn: "Thank you for your help!", exampleVi: "Cảm ơn bạn đã giúp đỡ!", topicId: "greetings"),
        VocabWord(id: "w_004", english: "You're welcome", partOfSpeech: "phrase", ipa: "/jʊr ˈwel.kəm/", vietnamese: "Không có gì", exampleEn: "You're welcome! Anytime.", exampleVi: "Không có gì! Lúc nào cũng sẵn lòng.", topicId: "greetings"),
        VocabWord(id: "w_005", english: "Sorry", partOfSpeech: "adj.", ipa: "/ˈsɑːr.i/", vietnamese: "Xin lỗi (nhận lỗi)", exampleEn: "I'm sorry I'm late.", exampleVi: "Tôi xin lỗi vì đến muộn.", topicId: "greetings"),
        VocabWord(id: "w_006", english: "Please", partOfSpeech: "adv.", ipa: "/pliːz/", vietnamese: "Làm ơn, vui lòng", exampleEn: "Could you speak slowly, please?", exampleVi: "Bạn có thể nói chậm lại được không?", topicId: "greetings"),
        VocabWord(id: "w_007", english: "Understand", partOfSpeech: "v.", ipa: "/ˌʌn.dərˈstænd/", vietnamese: "Hiểu", exampleEn: "I understand what you mean.", exampleVi: "Tôi hiểu ý bạn nói.", topicId: "greetings"),
        VocabWord(id: "w_008", english: "Repeat", partOfSpeech: "v.", ipa: "/rɪˈpiːt/", vietnamese: "Nhắc lại", exampleEn: "Can you repeat that, please?", exampleVi: "Bạn có thể nhắc lại câu đó không?", topicId: "greetings"),
        VocabWord(id: "w_009", english: "Introduce", partOfSpeech: "v.", ipa: "/ˌɪn.trəˈduːs/", vietnamese: "Giới thiệu", exampleEn: "Let me introduce myself.", exampleVi: "Để tôi tự giới thiệu về bản thân.", topicId: "greetings"),
        VocabWord(id: "w_010", english: "See you later", partOfSpeech: "phrase", ipa: "/siː juː ˈleɪ.tər/", vietnamese: "Hẹn gặp lại sau", exampleEn: "I have to go now. See you later!", exampleVi: "Tôi phải đi bây giờ. Hẹn gặp lại sau!", topicId: "greetings"),
        VocabWord(id: "w_011", english: "Of course", partOfSpeech: "phrase", ipa: "/əv kɔːrs/", vietnamese: "Tất nhiên rồi", exampleEn: "Of course, I can help you.", exampleVi: "Tất nhiên rồi, tôi có thể giúp bạn.", topicId: "greetings"),
        VocabWord(id: "w_012", english: "No problem", partOfSpeech: "phrase", ipa: "/noʊ ˈprɑː.bləm/", vietnamese: "Không vấn đề gì", exampleEn: "No problem, take your time.", exampleVi: "Không sao đâu, cứ từ từ nhé.", topicId: "greetings"),

        // 2. Food & Restaurant
        VocabWord(id: "w_013", english: "Menu", partOfSpeech: "n.", ipa: "/ˈmen.juː/", vietnamese: "Thực đơn", exampleEn: "Can I see the menu, please?", exampleVi: "Cho tôi xem thực đơn được không?", topicId: "food"),
        VocabWord(id: "w_014", english: "Order", partOfSpeech: "v.", ipa: "/ˈɔːr.dər/", vietnamese: "Gọi món, đặt hàng", exampleEn: "Are you ready to order?", exampleVi: "Bạn đã sẵn sàng gọi món chưa?", topicId: "food"),
        VocabWord(id: "w_015", english: "Delicious", partOfSpeech: "adj.", ipa: "/dɪˈlɪʃ.əs/", vietnamese: "Ngon tuyệt", exampleEn: "This pho is really delicious!", exampleVi: "Món phở này thực sự rất ngon!", topicId: "food"),
        VocabWord(id: "w_016", english: "Bill", partOfSpeech: "n.", ipa: "/bɪl/", vietnamese: "Hóa đơn tính tiền", exampleEn: "Could we have the bill, please?", exampleVi: "Cho chúng tôi xin hóa đơn nhé?", topicId: "food"),
        VocabWord(id: "w_017", english: "Water", partOfSpeech: "n.", ipa: "/ˈwɔː.tər/", vietnamese: "Nước uống", exampleEn: "I'd like a glass of cold water.", exampleVi: "Tôi muốn một ly nước lạnh.", topicId: "food"),
        VocabWord(id: "w_018", english: "Coffee", partOfSpeech: "n.", ipa: "/ˈkɔː.fi/", vietnamese: "Cà phê", exampleEn: "One iced milk coffee, please.", exampleVi: "Cho tôi một ly cà phê sữa đá nhé.", topicId: "food"),
        VocabWord(id: "w_019", english: "Breakfast", partOfSpeech: "n.", ipa: "/ˈbrek.fəst/", vietnamese: "Bữa sáng", exampleEn: "What do you usually eat for breakfast?", exampleVi: "Bạn thường ăn gì vào bữa sáng?", topicId: "food"),
        VocabWord(id: "w_020", english: "Hungry", partOfSpeech: "adj.", ipa: "/ˈhʌŋ.ɡri/", vietnamese: "Đói bụng", exampleEn: "I'm very hungry. Let's eat!", exampleVi: "Tôi đói lắm rồi. Đi ăn thôi!", topicId: "food"),
        VocabWord(id: "w_021", english: "Spicy", partOfSpeech: "adj.", ipa: "/ˈspaɪ.si/", vietnamese: "Cay", exampleEn: "I can't eat very spicy food.", exampleVi: "Tôi không ăn được đồ quá cay.", topicId: "food"),
        VocabWord(id: "w_022", english: "Take away", partOfSpeech: "phrase", ipa: "/teɪk əˈweɪ/", vietnamese: "Mang đi", exampleEn: "Is this for here or to take away?", exampleVi: "Bạn dùng ở đây hay mang đi?", topicId: "food"),

        // 3. Shopping & Money
        VocabWord(id: "w_023", english: "Price", partOfSpeech: "n.", ipa: "/praɪs/", vietnamese: "Giá tiền", exampleEn: "What is the price of this shirt?", exampleVi: "Chiếc áo sơ mi này giá bao nhiêu?", topicId: "shopping"),
        VocabWord(id: "w_024", english: "Cheap", partOfSpeech: "adj.", ipa: "/tʃiːp/", vietnamese: "Rẻ", exampleEn: "These shoes are nice and cheap.", exampleVi: "Đôi giày này vừa đẹp vừa rẻ.", topicId: "shopping"),
        VocabWord(id: "w_025", english: "Expensive", partOfSpeech: "adj.", ipa: "/ɪkˈspen.sɪv/", vietnamese: "Đắt tiền", exampleEn: "That watch is too expensive for me.", exampleVi: "Chiếc đồng hồ đó quá đắt đối với tôi.", topicId: "shopping"),
        VocabWord(id: "w_026", english: "Discount", partOfSpeech: "n.", ipa: "/ˈdɪs.kaʊnt/", vietnamese: "Giảm giá", exampleEn: "Do you have any discount today?", exampleVi: "Hôm nay cửa hàng có giảm giá không?", topicId: "shopping"),
        VocabWord(id: "w_027", english: "Try on", partOfSpeech: "v.", ipa: "/traɪ ɑːn/", vietnamese: "Mặc thử", exampleEn: "Can I try on this jacket?", exampleVi: "Tôi có thể mặc thử chiếc áo khoác này không?", topicId: "shopping"),
        VocabWord(id: "w_028", english: "Size", partOfSpeech: "n.", ipa: "/saɪz/", vietnamese: "Kích cỡ", exampleEn: "Do you have a larger size?", exampleVi: "Bạn có cỡ lớn hơn không?", topicId: "shopping"),
        VocabWord(id: "w_029", english: "Cash", partOfSpeech: "n.", ipa: "/kæʃ/", vietnamese: "Tiền mặt", exampleEn: "I will pay in cash.", exampleVi: "Tôi sẽ thanh toán bằng tiền mặt.", topicId: "shopping"),
        VocabWord(id: "w_030", english: "Card", partOfSpeech: "n.", ipa: "/kɑːrd/", vietnamese: "Thẻ (ngân hàng)", exampleEn: "Can I pay by credit card?", exampleVi: "Tôi có thể trả bằng thẻ tín dụng không?", topicId: "shopping"),
        VocabWord(id: "w_031", english: "Receipt", partOfSpeech: "n.", ipa: "/rɪˈsiːt/", vietnamese: "Biên lai, hóa đơn", exampleEn: "Here is your receipt.", exampleVi: "Biên lai của bạn đây ạ.", topicId: "shopping"),
        VocabWord(id: "w_032", english: "Change", partOfSpeech: "n.", ipa: "/tʃeɪndʒ/", vietnamese: "Tiền thối lại", exampleEn: "Keep the change, please.", exampleVi: "Bạn cứ giữ tiền thừa nhé.", topicId: "shopping"),

        // 4. Travel & Directions
        VocabWord(id: "w_033", english: "Turn left", partOfSpeech: "phrase", ipa: "/tɜːrn left/", vietnamese: "Rẽ trái", exampleEn: "Turn left at the traffic light.", exampleVi: "Rẽ trái ở đèn giao thông.", topicId: "travel"),
        VocabWord(id: "w_034", english: "Turn right", partOfSpeech: "phrase", ipa: "/tɜːrn raɪt/", vietnamese: "Rẽ phải", exampleEn: "Turn right after the bank.", exampleVi: "Rẽ phải sau ngân hàng.", topicId: "travel"),
        VocabWord(id: "w_035", english: "Go straight", partOfSpeech: "phrase", ipa: "/ɡoʊ streɪt/", vietnamese: "Đi thẳng", exampleEn: "Go straight for two hundred meters.", exampleVi: "Đi thẳng khoảng hai trăm mét.", topicId: "travel"),
        VocabWord(id: "w_036", english: "Airport", partOfSpeech: "n.", ipa: "/ˈer.pɔːrt/", vietnamese: "Sân bay", exampleEn: "How far is it to the airport?", exampleVi: "Từ đây ra sân bay bao xa?", topicId: "travel"),
        VocabWord(id: "w_037", english: "Ticket", partOfSpeech: "n.", ipa: "/ˈtɪk.ɪt/", vietnamese: "Vé (xe, máy bay)", exampleEn: "I need a round-trip ticket.", exampleVi: "Tôi cần mua một vé khứ hồi.", topicId: "travel"),
        VocabWord(id: "w_038", english: "Hotel", partOfSpeech: "n.", ipa: "/hoʊˈtel/", vietnamese: "Khách sạn", exampleEn: "I booked a room at this hotel.", exampleVi: "Tôi đã đặt một phòng ở khách sạn này.", topicId: "travel"),
        VocabWord(id: "w_039", english: "Passport", partOfSpeech: "n.", ipa: "/ˈpæs.pɔːrt/", vietnamese: "Hộ chiếu", exampleEn: "May I see your passport, please?", exampleVi: "Cho tôi xem hộ chiếu của bạn được không?", topicId: "travel"),
        VocabWord(id: "w_040", english: "Nearby", partOfSpeech: "adv./adj.", ipa: "/ˌnɪrˈbaɪ/", vietnamese: "Ở gần đây", exampleEn: "Is there a pharmacy nearby?", exampleVi: "Gần đây có hiệu thuốc nào không?", topicId: "travel"),
        VocabWord(id: "w_041", english: "Luggage", partOfSpeech: "n.", ipa: "/ˈlʌɡ.ɪdʒ/", vietnamese: "Hành lý", exampleEn: "Where can I pick up my luggage?", exampleVi: "Tôi có thể lấy hành lý ở đâu?", topicId: "travel"),
        VocabWord(id: "w_042", english: "Arrive", partOfSpeech: "v.", ipa: "/əˈraɪv/", vietnamese: "Đến nơi", exampleEn: "What time does the train arrive?", exampleVi: "Mấy giờ thì tàu đến nơi?", topicId: "travel"),

        // 5. Daily Life & Family
        VocabWord(id: "w_043", english: "Family", partOfSpeech: "n.", ipa: "/ˈfæm.əl.i/", vietnamese: "Gia đình", exampleEn: "I live with my family.", exampleVi: "Tôi sống cùng gia đình mình.", topicId: "daily"),
        VocabWord(id: "w_044", english: "Friend", partOfSpeech: "n.", ipa: "/frend/", vietnamese: "Bạn bè", exampleEn: "She is my best friend.", exampleVi: "Cô ấy là bạn thân nhất của tôi.", topicId: "daily"),
        VocabWord(id: "w_045", english: "Wake up", partOfSpeech: "v.", ipa: "/weɪk ʌp/", vietnamese: "Thức dậy", exampleEn: "I wake up at six every morning.", exampleVi: "Tôi thức dậy lúc 6 giờ mỗi sáng.", topicId: "daily"),
        VocabWord(id: "w_046", english: "Cook", partOfSpeech: "v.", ipa: "/kʊk/", vietnamese: "Nấu ăn", exampleEn: "My mother cooks dinner every day.", exampleVi: "Mẹ tôi nấu bữa tối mỗi ngày.", topicId: "daily"),
        VocabWord(id: "w_047", english: "Clean", partOfSpeech: "v./adj.", ipa: "/kliːn/", vietnamese: "Dọn dẹp / sạch sẽ", exampleEn: "I need to clean my room.", exampleVi: "Tôi cần dọn dẹp phòng của mình.", topicId: "daily"),
        VocabWord(id: "w_048", english: "Hobby", partOfSpeech: "n.", ipa: "/ˈhɑː.bi/", vietnamese: "Sở thích", exampleEn: "My favorite hobby is reading.", exampleVi: "Sở thích yêu thích của tôi là đọc sách.", topicId: "daily"),
        VocabWord(id: "w_049", english: "Weekend", partOfSpeech: "n.", ipa: "/ˈwiːk.end/", vietnamese: "Cuối tuần", exampleEn: "What are your plans for the weekend?", exampleVi: "Bạn có kế hoạch gì cho cuối tuần không?", topicId: "daily"),
        VocabWord(id: "w_050", english: "Relax", partOfSpeech: "v.", ipa: "/rɪˈlæks/", vietnamese: "Thư giãn", exampleEn: "I like to relax and listen to music.", exampleVi: "Tôi thích thư giãn và nghe nhạc.", topicId: "daily"),
        VocabWord(id: "w_051", english: "Phone number", partOfSpeech: "n.", ipa: "/foʊn ˈnʌm.bər/", vietnamese: "Số điện thoại", exampleEn: "Can I have your phone number?", exampleVi: "Tôi có thể xin số điện thoại của bạn không?", topicId: "daily"),
        VocabWord(id: "w_052", english: "Address", partOfSpeech: "n.", ipa: "/ˈæd.res/", vietnamese: "Địa chỉ", exampleEn: "Please send me your home address.", exampleVi: "Vui lòng gửi cho tôi địa chỉ nhà bạn.", topicId: "daily"),

        // 6. Basic Work
        VocabWord(id: "w_053", english: "Meeting", partOfSpeech: "n.", ipa: "/ˈmiː.tɪŋ/", vietnamese: "Cuộc họp", exampleEn: "We have a meeting at ten o'clock.", exampleVi: "Chúng tôi có cuộc họp lúc 10 giờ.", topicId: "work"),
        VocabWord(id: "w_054", english: "Schedule", partOfSpeech: "n.", ipa: "/ˈskedʒ.uːl/", vietnamese: "Lịch trình", exampleEn: "Let me check my schedule first.", exampleVi: "Để tôi kiểm tra lịch trình trước đã.", topicId: "work"),
        VocabWord(id: "w_055", english: "Busy", partOfSpeech: "adj.", ipa: "/ˈbɪz.i/", vietnamese: "Bận rộn", exampleEn: "I'm a bit busy right now.", exampleVi: "Bây giờ tôi đang hơi bận một chút.", topicId: "work"),
        VocabWord(id: "w_056", english: "Email", partOfSpeech: "n./v.", ipa: "/ˈiː.meɪl/", vietnamese: "Thư điện tử / gửi mail", exampleEn: "I will send you an email tonight.", exampleVi: "Tối nay tôi sẽ gửi email cho bạn.", topicId: "work"),
        VocabWord(id: "w_057", english: "Colleague", partOfSpeech: "n.", ipa: "/ˈkɑː.liːɡ/", vietnamese: "Đồng nghiệp", exampleEn: "My colleagues are very friendly.", exampleVi: "Đồng nghiệp của tôi rất thân thiện.", topicId: "work"),
        VocabWord(id: "w_058", english: "Finish", partOfSpeech: "v.", ipa: "/ˈfɪn.ɪʃ/", vietnamese: "Hoàn thành", exampleEn: "I will finish this report today.", exampleVi: "Tôi sẽ hoàn thành báo cáo này hôm nay.", topicId: "work"),
        VocabWord(id: "w_059", english: "Confirm", partOfSpeech: "v.", ipa: "/kənˈfɜːrm/", vietnamese: "Xác nhận", exampleEn: "Please confirm the time with me.", exampleVi: "Vui lòng xác nhận lại thời gian với tôi.", topicId: "work"),
        VocabWord(id: "w_060", english: "Team", partOfSpeech: "n.", ipa: "/tiːm/", vietnamese: "Đội, nhóm", exampleEn: "We work well as a team.", exampleVi: "Chúng tôi làm việc nhóm rất ăn ý.", topicId: "work"),

        // 7. Time & Weather
        VocabWord(id: "w_061", english: "Today", partOfSpeech: "n./adv.", ipa: "/təˈdeɪ/", vietnamese: "Hôm nay", exampleEn: "The weather is great today.", exampleVi: "Thời tiết hôm nay thật đẹp.", topicId: "time"),
        VocabWord(id: "w_062", english: "Tomorrow", partOfSpeech: "n./adv.", ipa: "/təˈmɑːr.oʊ/", vietnamese: "Ngày mai", exampleEn: "Let's meet tomorrow morning.", exampleVi: "Hãy gặp nhau vào sáng mai nhé.", topicId: "time"),
        VocabWord(id: "w_063", english: "Yesterday", partOfSpeech: "n./adv.", ipa: "/ˈjes.tər.deɪ/", vietnamese: "Hôm qua", exampleEn: "I went to the market yesterday.", exampleVi: "Hôm qua tôi đã đi chợ.", topicId: "time"),
        VocabWord(id: "w_064", english: "Early", partOfSpeech: "adv./adj.", ipa: "/ˈɜːr.li/", vietnamese: "Sớm", exampleEn: "Try to arrive ten minutes early.", exampleVi: "Hãy cố gắng đến sớm mười phút.", topicId: "time"),
        VocabWord(id: "w_065", english: "Sunny", partOfSpeech: "adj.", ipa: "/ˈsʌn.i/", vietnamese: "Có nắng", exampleEn: "It is warm and sunny outside.", exampleVi: "Bên ngoài trời ấm áp và có nắng.", topicId: "time"),
        VocabWord(id: "w_066", english: "Rainy", partOfSpeech: "adj.", ipa: "/ˈreɪ.ni/", vietnamese: "Có mưa", exampleEn: "Bring an umbrella, it looks rainy.", exampleVi: "Mang theo ô nhé, trời trông sắp mưa.", topicId: "time"),
        VocabWord(id: "w_067", english: "Cold", partOfSpeech: "adj.", ipa: "/koʊld/", vietnamese: "Lạnh", exampleEn: "It gets cold at night in Da Lat.", exampleVi: "Ban đêm ở Đà Lạt trời trở lạnh.", topicId: "time"),
        VocabWord(id: "w_068", english: "Sometimes", partOfSpeech: "adv.", ipa: "/ˈsʌm.taɪmz/", vietnamese: "Thỉnh thoảng", exampleEn: "I sometimes drink tea in the afternoon.", exampleVi: "Thỉnh thoảng tôi uống trà vào buổi chiều.", topicId: "time"),

        // 8. Health & Feelings
        VocabWord(id: "w_069", english: "Happy", partOfSpeech: "adj.", ipa: "/ˈhæp.i/", vietnamese: "Vui vẻ, hạnh phúc", exampleEn: "I'm so happy to see you again.", exampleVi: "Tôi rất vui khi được gặp lại bạn.", topicId: "health"),
        VocabWord(id: "w_070", english: "Tired", partOfSpeech: "adj.", ipa: "/taɪərd/", vietnamese: "Mệt mỏi", exampleEn: "I feel tired after a long day.", exampleVi: "Tôi thấy mệt sau một ngày dài.", topicId: "health"),
        VocabWord(id: "w_071", english: "Headache", partOfSpeech: "n.", ipa: "/ˈhed.eɪk/", vietnamese: "Đau đầu", exampleEn: "I have a slight headache.", exampleVi: "Tôi bị đau đầu nhẹ.", topicId: "health"),
        VocabWord(id: "w_072", english: "Medicine", partOfSpeech: "n.", ipa: "/ˈmed.ɪ.sən/", vietnamese: "Thuốc uống", exampleEn: "Remember to take your medicine.", exampleVi: "Nhớ uống thuốc đúng giờ nhé.", topicId: "health"),
        VocabWord(id: "w_073", english: "Rest", partOfSpeech: "v./n.", ipa: "/rest/", vietnamese: "Nghỉ ngơi", exampleEn: "You should get some rest.", exampleVi: "Bạn nên nghỉ ngơi một chút.", topicId: "health"),
        VocabWord(id: "w_074", english: "Excited", partOfSpeech: "adj.", ipa: "/ɪkˈsaɪ.tɪd/", vietnamese: "Hào hứng", exampleEn: "I'm excited about our trip!", exampleVi: "Tôi rất hào hứng về chuyến đi của chúng ta!", topicId: "health"),
        VocabWord(id: "w_075", english: "Worried", partOfSpeech: "adj.", ipa: "/ˈwɜːr.id/", vietnamese: "Lo lắng", exampleEn: "Don't be worried, everything is fine.", exampleVi: "Đừng lo lắng, mọi chuyện đều ổn.", topicId: "health"),
        VocabWord(id: "w_076", english: "Healthy", partOfSpeech: "adj.", ipa: "/ˈhel.θi/", vietnamese: "Khỏe mạnh, lành mạnh", exampleEn: "Eating vegetables keeps you healthy.", exampleVi: "Ăn rau giúp bạn luôn khỏe mạnh.", topicId: "health")
    ]

    static let dialogues: [DialogueLesson] = [
        DialogueLesson(
            id: "d_01",
            title: "Làm quen lần đầu",
            subtitle: "Chào hỏi, hỏi tên và quê quán",
            icon: "person.2.fill",
            level: "Cơ bản A1",
            lines: [
                DialogueLine(id: "d01_1", speaker: "A", english: "Hi! My name is Nam. What's your name?", vietnamese: "Chào bạn! Tên mình là Nam. Bạn tên gì?", pronunciationTip: "What's đọc gọn là /wʌts/"),
                DialogueLine(id: "d01_2", speaker: "B", english: "Hello Nam! I'm Lisa. Nice to meet you.", vietnamese: "Chào Nam! Mình là Lisa. Rất vui được gặp bạn.", pronunciationTip: "Nice to meet you nối âm nhẹ ở meet-you"),
                DialogueLine(id: "d01_3", speaker: "A", english: "Nice to meet you too. Where are you from?", vietnamese: "Mình cũng rất vui được gặp bạn. Bạn đến từ đâu?", pronunciationTip: "Lên giọng nhẹ cuối câu hỏi nếu thân mật"),
                DialogueLine(id: "d01_4", speaker: "B", english: "I'm from Australia. What about you?", vietnamese: "Mình đến từ Úc. Còn bạn thì sao?", pronunciationTip: "What about nối âm thành /wʌ.təˈbaʊt/"),
                DialogueLine(id: "d01_5", speaker: "A", english: "I'm from Vietnam. Is this your first time here?", vietnamese: "Mình đến từ Việt Nam. Đây có phải lần đầu bạn đến đây không?", pronunciationTip: "First time đọc rõ âm /t/ ở giữa"),
                DialogueLine(id: "d01_6", speaker: "B", english: "Yes, it is! I really love the food here.", vietnamese: "Đúng vậy! Mình thực sự rất thích đồ ăn ở đây.", pronunciationTip: "Yes, it is nối âm /ɪ.tɪz/")
            ]
        ),
        DialogueLesson(
            id: "d_02",
            title: "Gọi đồ ở quán cà phê",
            subtitle: "Chọn đồ uống, kích cỡ và thanh toán",
            icon: "cup.and.saucer.fill",
            level: "Cơ bản A1",
            lines: [
                DialogueLine(id: "d02_1", speaker: "Nhân viên", english: "Good morning! What can I get for you today?", vietnamese: "Chào buổi sáng! Hôm nay bạn muốn dùng gì ạ?", pronunciationTip: "Can I nối âm /kæ.naɪ/"),
                DialogueLine(id: "d02_2", speaker: "Bạn", english: "Hi, I'd like an iced milk coffee, please.", vietnamese: "Chào bạn, cho mình một ly cà phê sữa đá nhé.", pronunciationTip: "I'd like phát âm gọn /aɪd laɪk/"),
                DialogueLine(id: "d02_3", speaker: "Nhân viên", english: "Sure. Would you like a medium or a large size?", vietnamese: "Dạ vâng. Bạn muốn cỡ vừa hay cỡ lớn ạ?", pronunciationTip: "Would you nối âm thành /wʊ.dʒuː/"),
                DialogueLine(id: "d02_4", speaker: "Bạn", english: "A medium size, with less sugar please.", vietnamese: "Cỡ vừa và ít đường giúp mình nhé.", pronunciationTip: "Less sugar nhấn nhẹ vào 'less'"),
                DialogueLine(id: "d02_5", speaker: "Nhân viên", english: "Got it. That will be three dollars.", vietnamese: "Mình nhớ rồi. Của bạn hết 3 đô ạ.", pronunciationTip: "Got it đọc tự nhiên kiểu Mỹ /ˈɡɑː.ɾɪt/"),
                DialogueLine(id: "d02_6", speaker: "Bạn", english: "Here you go. Thank you!", vietnamese: "Tiền đây ạ. Cảm ơn bạn!", pronunciationTip: "Here you go dùng rất tự nhiên khi đưa đồ/tiền")
            ]
        ),
        DialogueLesson(
            id: "d_03",
            title: "Hỏi đường đi lại",
            subtitle: "Tìm địa điểm gần nhất khi đi ngoài phố",
            icon: "signpost.right.fill",
            level: "Cơ bản A1",
            lines: [
                DialogueLine(id: "d03_1", speaker: "Bạn", english: "Excuse me, could you help me?", vietnamese: "Xin lỗi, bạn có thể giúp tôi một chút không?", pronunciationTip: "Could you nối âm /kʊ.dʒuː/"),
                DialogueLine(id: "d03_2", speaker: "Người đi đường", english: "Sure! Where do you want to go?", vietnamese: "Tất nhiên rồi! Bạn muốn đi đâu?", pronunciationTip: "Want to nói nhanh thường thành 'wanna'"),
                DialogueLine(id: "d03_3", speaker: "Bạn", english: "I'm looking for the nearest bus station.", vietnamese: "Tôi đang tìm trạm xe buýt gần nhất.", pronunciationTip: "Looking for nối nhẹ âm /ŋ/"),
                DialogueLine(id: "d03_4", speaker: "Người đi đường", english: "Go straight ahead, then turn right at the corner.", vietnamese: "Bạn cứ đi thẳng, sau đó rẽ phải ở góc đường.", pronunciationTip: "Straight ahead nối âm /streɪ.təˈhed/"),
                DialogueLine(id: "d03_5", speaker: "Bạn", english: "Is it far from here?", vietnamese: "Từ đây đến đó có xa không?", pronunciationTip: "Is it nối âm /ɪ.zɪt/"),
                DialogueLine(id: "d03_6", speaker: "Người đi đường", english: "No, it's just a five-minute walk.", vietnamese: "Không đâu, đi bộ chỉ mất khoảng 5 phút thôi.", pronunciationTip: "Five-minute không thêm 's' vào minute")
            ]
        ),
        DialogueLesson(
            id: "d_04",
            title: "Mua sắm & hỏi giá",
            subtitle: "Hỏi size, thử đồ và xin giảm giá",
            icon: "cart.fill",
            level: "Cơ bản A2",
            lines: [
                DialogueLine(id: "d04_1", speaker: "Bạn", english: "Excuse me, how much is this T-shirt?", vietnamese: "Xin lỗi, chiếc áo thun này bao nhiêu tiền vậy?", pronunciationTip: "How much is nối âm /mʌ.tʃɪz/"),
                DialogueLine(id: "d04_2", speaker: "Bán hàng", english: "It's twenty dollars. Would you like to try it on?", vietnamese: "Áo này 20 đô ạ. Bạn có muốn mặc thử không?", pronunciationTip: "Try it on nối âm /traɪ.jɪ.tɑːn/"),
                DialogueLine(id: "d04_3", speaker: "Bạn", english: "Yes, please. Do you have it in size large?", vietnamese: "Có ạ. Bạn có cỡ L không?", pronunciationTip: "Have it in nối âm mềm"),
                DialogueLine(id: "d04_4", speaker: "Bán hàng", english: "Yes, here is a large. The fitting room is over there.", vietnamese: "Có ạ, cỡ L đây. Phòng thử đồ ở đằng kia nhé.", pronunciationTip: "Over there = ở đằng kia"),
                DialogueLine(id: "d04_5", speaker: "Bạn", english: "It fits great! Can I pay by card?", vietnamese: "Mặc vừa lắm! Tôi trả bằng thẻ được không?", pronunciationTip: "Fits đọc rõ âm cuối /s/"),
                DialogueLine(id: "d04_6", speaker: "Bán hàng", english: "Of course. Please tap your card here.", vietnamese: "Tất nhiên rồi. Mời bạn chạm thẻ ở đây ạ.", pronunciationTip: "Tap your card = chạm thẻ thanh toán")
            ]
        ),
        DialogueLesson(
            id: "d_05",
            title: "Hẹn gặp cuối tuần",
            subtitle: "Rủ bạn đi chơi và chốt thời gian",
            icon: "calendar.badge.clock",
            level: "Cơ bản A2",
            lines: [
                DialogueLine(id: "d05_1", speaker: "A", english: "Are you free this Saturday evening?", vietnamese: "Tối thứ Bảy tuần này bạn có rảnh không?", pronunciationTip: "Lên giọng ở cuối câu hỏi Yes/No"),
                DialogueLine(id: "d05_2", speaker: "B", english: "Yes, I don't have any plans yet. Why?", vietnamese: "Có, mình chưa có kế hoạch gì cả. Sao thế?", pronunciationTip: "Don't have any đọc lướt tự nhiên"),
                DialogueLine(id: "d05_3", speaker: "A", english: "Do you want to grab dinner together?", vietnamese: "Bạn có muốn đi ăn tối cùng nhau không?", pronunciationTip: "Grab dinner = đi ăn tối (rất tự nhiên)"),
                DialogueLine(id: "d05_4", speaker: "B", english: "Sounds great! What time should we meet?", vietnamese: "Nghe tuyệt đấy! Mấy giờ chúng ta gặp nhau?", pronunciationTip: "Sounds great nhớ phát âm /z/ ở sounds"),
                DialogueLine(id: "d05_5", speaker: "A", english: "How about seven o'clock near the park?", vietnamese: "7 giờ ở gần công viên thì sao?", pronunciationTip: "How about = thế còn ... thì sao?"),
                DialogueLine(id: "d05_6", speaker: "B", english: "Perfect! See you on Saturday.", vietnamese: "Quá chuẩn! Hẹn gặp bạn vào thứ Bảy nhé.", pronunciationTip: "On Saturday luôn dùng giới từ 'on' cho thứ")
            ]
        )
    ]

    static let survivalPhrases: [SurvivalPhrase] = [
        SurvivalPhrase(id: "p_01", category: "Cấp cứu giao tiếp", english: "Could you speak a bit slower, please?", vietnamese: "Bạn có thể nói chậm hơn một chút được không?", ipa: "/kʊd juː spiːk ə bɪt ˈsloʊ.ər pliːz/"),
        SurvivalPhrase(id: "p_02", category: "Cấp cứu giao tiếp", english: "Sorry, I didn't catch that.", vietnamese: "Xin lỗi, tôi chưa nghe kịp câu vừa rồi.", ipa: "/ˈsɑːr.i aɪ ˈdɪd.ənt kætʃ ðæt/"),
        SurvivalPhrase(id: "p_03", category: "Cấp cứu giao tiếp", english: "What does this word mean?", vietnamese: "Từ này có nghĩa là gì vậy?", ipa: "/wʌt dʌz ðɪs wɜːrd miːn/"),
        SurvivalPhrase(id: "p_04", category: "Cấp cứu giao tiếp", english: "How do you say this in English?", vietnamese: "Cái này trong tiếng Anh nói thế nào?", ipa: "/haʊ duː juː seɪ ðɪs ɪn ˈɪŋ.ɡlɪʃ/"),
        SurvivalPhrase(id: "p_05", category: "Lịch sự hằng ngày", english: "How is your day going?", vietnamese: "Hôm nay của bạn thế nào rồi?", ipa: "/haʊ ɪz jʊr deɪ ˈɡoʊ.ɪŋ/"),
        SurvivalPhrase(id: "p_06", category: "Lịch sự hằng ngày", english: "Have a nice day!", vietnamese: "Chúc bạn một ngày tốt lành!", ipa: "/hæv ə naɪs deɪ/"),
        SurvivalPhrase(id: "p_07", category: "Lịch sự hằng ngày", english: "Thank you so much for your help.", vietnamese: "Cảm ơn bạn rất nhiều vì đã giúp đỡ.", ipa: "/ˈθæŋk juː soʊ mʌtʃ fɔːr jʊr help/"),
        SurvivalPhrase(id: "p_08", category: "Đi ăn & Mua sắm", english: "I'm just looking, thank you.", vietnamese: "Tôi chỉ xem qua thôi, cảm ơn bạn.", ipa: "/aɪm dʒʌst ˈlʊk.ɪŋ ˈθæŋk juː/"),
        SurvivalPhrase(id: "p_09", category: "Đi ăn & Mua sắm", english: "Can I get the check, please?", vietnamese: "Cho tôi tính tiền nhé?", ipa: "/kæn aɪ ɡet ðə tʃek pliːz/"),
        SurvivalPhrase(id: "p_10", category: "Hỏi thăm & Công việc", english: "Let me know if you need anything.", vietnamese: "Cứ báo tôi nếu bạn cần gì nhé.", ipa: "/let miː noʊ ɪf juː niːd ˈen.i.θɪŋ/")
    ]

    static let roleplayScenarios: [RoleplayScenario] = [
        RoleplayScenario(
            id: "rp_free",
            title: "Trò chuyện tự do",
            icon: "bubble.left.and.bubble.right.fill",
            description: "Nói chuyện hằng ngày với gia sư thân thiện",
            starterEnglish: "Hi there! How are you doing today?",
            starterVietnamese: "Chào bạn! Hôm nay bạn thế nào?",
            systemInstruction: "Have a friendly, simple daily small talk conversation about hobbies, weather, food, or daily routines."
        ),
        RoleplayScenario(
            id: "rp_cafe",
            title: "Gọi đồ ở quán cà phê",
            icon: "cup.and.saucer.fill",
            description: "Tập gọi đồ uống, chọn đá/đường, tính tiền",
            starterEnglish: "Welcome to Sunny Cafe! What would you like to drink today?",
            starterVietnamese: "Chào mừng đến Sunny Cafe! Hôm nay bạn muốn uống gì ạ?",
            systemInstruction: "Act as a polite cafe barista taking the user's coffee or tea order."
        ),
        RoleplayScenario(
            id: "rp_shop",
            title: "Mua sắm quần áo",
            icon: "bag.fill",
            description: "Hỏi giá, chọn màu sắc, kích cỡ",
            starterEnglish: "Hello! Welcome to our store. Are you looking for anything special?",
            starterVietnamese: "Xin chào! Chào mừng đến cửa hàng. Bạn đang tìm món đồ nào đặc biệt không?",
            systemInstruction: "Act as a helpful clothing shop assistant helping the customer find clothes, sizes, and prices."
        ),
        RoleplayScenario(
            id: "rp_travel",
            title: "Hỏi đường & Du lịch",
            icon: "airplane",
            description: "Check-in khách sạn hoặc hỏi đường đi lại",
            starterEnglish: "Hello! Welcome to Central Hotel. Do you have a reservation?",
            starterVietnamese: "Xin chào! Chào mừng đến khách sạn Central. Bạn đã đặt phòng trước chưa?",
            systemInstruction: "Act as a friendly hotel receptionist helping a traveler check in and recommending local places."
        ),
        RoleplayScenario(
            id: "rp_work",
            title: "Giao tiếp công sở",
            icon: "briefcase.fill",
            description: "Giới thiệu bản thân, hẹn lịch họp cơ bản",
            starterEnglish: "Good morning! Nice to meet you. What do you do for work?",
            starterVietnamese: "Chào buổi sáng! Rất vui được gặp bạn. Bạn làm công việc gì vậy?",
            systemInstruction: "Act as a friendly new coworker getting to know the user at the office."
        )
    ]
}
