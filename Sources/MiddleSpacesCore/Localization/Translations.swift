extension Language {
    public var strings: Strings {
        switch self {
        case .english: return .english
        case .chinese: return .chinese
        case .hindi: return .hindi
        case .spanish: return .spanish
        case .arabic: return .arabic
        case .french: return .french
        case .german: return .german
        case .portuguese: return .portuguese
        case .italian: return .italian
        }
    }
}

private extension Strings {
    static let english = Strings(
        previousDesktop: "Previous desktop",
        nextDesktop: "Next desktop",
        noMoreDesktops: "No more desktops",
        missionControl: "Mission Control",
        appWindows: "App windows",
        closeAppWindows: "Close app windows",
        backToDesktop: "Back to desktop",
        backToApp: "Back to app",
        fullScreen: "Full screen",
        gesturesEnabled: "Gestures on",
        pauseWithControl: "Pause gestures while holding Control",
        enableWithControl: "Turn on gestures while holding Control",
        showIndicator: "Show indicator while dragging",
        openAtLogin: "Open at login",
        language: "Language",
        accessibilityNeeded: "Accessibility permission needed…",
        quit: "Quit",
        loginItemError: "Could not change the login setting"
    )

    static let chinese = Strings(
        previousDesktop: "上一个桌面",
        nextDesktop: "下一个桌面",
        noMoreDesktops: "没有更多桌面",
        missionControl: "调度中心",
        appWindows: "应用窗口",
        closeAppWindows: "关闭应用窗口",
        backToDesktop: "返回桌面",
        backToApp: "返回应用",
        fullScreen: "全屏",
        gesturesEnabled: "启用手势",
        pauseWithControl: "按住 Control 时暂停手势",
        enableWithControl: "按住 Control 时启用手势",
        showIndicator: "拖移时显示指示器",
        openAtLogin: "登录时打开",
        language: "语言",
        accessibilityNeeded: "需要辅助功能权限…",
        quit: "退出",
        loginItemError: "无法更改登录设置"
    )

    static let hindi = Strings(
        previousDesktop: "पिछला डेस्कटॉप",
        nextDesktop: "अगला डेस्कटॉप",
        noMoreDesktops: "और डेस्कटॉप नहीं हैं",
        missionControl: "Mission Control",
        appWindows: "ऐप की विंडो",
        closeAppWindows: "ऐप की विंडो बंद करें",
        backToDesktop: "डेस्कटॉप पर लौटें",
        backToApp: "ऐप पर लौटें",
        fullScreen: "फ़ुल स्क्रीन",
        gesturesEnabled: "जेस्चर चालू",
        pauseWithControl: "Control दबाए रखने पर जेस्चर रोकें",
        enableWithControl: "Control दबाए रखने पर जेस्चर चालू करें",
        showIndicator: "ड्रैग करते समय संकेतक दिखाएँ",
        openAtLogin: "लॉगिन पर खोलें",
        language: "भाषा",
        accessibilityNeeded: "ऐक्सेसिबिलिटी अनुमति चाहिए…",
        quit: "बंद करें",
        loginItemError: "लॉगिन सेटिंग बदली नहीं जा सकी"
    )

    static let spanish = Strings(
        previousDesktop: "Escritorio anterior",
        nextDesktop: "Escritorio siguiente",
        noMoreDesktops: "No hay más escritorios",
        missionControl: "Mission Control",
        appWindows: "Ventanas de la app",
        closeAppWindows: "Cerrar ventanas de la app",
        backToDesktop: "Volver al escritorio",
        backToApp: "Volver a la app",
        fullScreen: "Pantalla completa",
        gesturesEnabled: "Gestos activados",
        pauseWithControl: "Pausar gestos al mantener Control",
        enableWithControl: "Activar gestos al mantener Control",
        showIndicator: "Mostrar indicador al arrastrar",
        openAtLogin: "Abrir al iniciar sesión",
        language: "Idioma",
        accessibilityNeeded: "Falta el permiso de Accesibilidad…",
        quit: "Salir",
        loginItemError: "No se pudo cambiar el inicio de sesión"
    )

    static let arabic = Strings(
        previousDesktop: "سطح المكتب السابق",
        nextDesktop: "سطح المكتب التالي",
        noMoreDesktops: "لا توجد أسطح مكتب أخرى",
        missionControl: "Mission Control",
        appWindows: "نوافذ التطبيق",
        closeAppWindows: "إغلاق نوافذ التطبيق",
        backToDesktop: "العودة إلى سطح المكتب",
        backToApp: "العودة إلى التطبيق",
        fullScreen: "ملء الشاشة",
        gesturesEnabled: "الإيماءات مفعّلة",
        pauseWithControl: "إيقاف الإيماءات مؤقتًا أثناء الضغط على Control",
        enableWithControl: "تفعيل الإيماءات أثناء الضغط على Control",
        showIndicator: "إظهار مؤشر التقدّم أثناء السحب",
        openAtLogin: "الفتح عند تسجيل الدخول",
        language: "اللغة",
        accessibilityNeeded: "يلزم إذن تسهيلات الاستخدام…",
        quit: "إنهاء",
        loginItemError: "تعذّر تغيير إعداد تسجيل الدخول"
    )

    static let french = Strings(
        previousDesktop: "Bureau précédent",
        nextDesktop: "Bureau suivant",
        noMoreDesktops: "Aucun autre bureau",
        missionControl: "Mission Control",
        appWindows: "Fenêtres de l’app",
        closeAppWindows: "Fermer les fenêtres de l’app",
        backToDesktop: "Retour au bureau",
        backToApp: "Retour à l’app",
        fullScreen: "Plein écran",
        gesturesEnabled: "Gestes activés",
        pauseWithControl: "Suspendre les gestes en maintenant Contrôle",
        enableWithControl: "Activer les gestes en maintenant Contrôle",
        showIndicator: "Afficher l’indicateur pendant le glissement",
        openAtLogin: "Ouvrir à l’ouverture de session",
        language: "Langue",
        accessibilityNeeded: "Autorisation d’accessibilité requise…",
        quit: "Quitter",
        loginItemError: "Impossible de modifier l’ouverture de session"
    )

    static let german = Strings(
        previousDesktop: "Vorheriger Schreibtisch",
        nextDesktop: "Nächster Schreibtisch",
        noMoreDesktops: "Keine weiteren Schreibtische",
        missionControl: "Mission Control",
        appWindows: "App-Fenster",
        closeAppWindows: "App-Fenster schließen",
        backToDesktop: "Zurück zum Schreibtisch",
        backToApp: "Zurück zur App",
        fullScreen: "Vollbild",
        gesturesEnabled: "Gesten aktiviert",
        pauseWithControl: "Gesten pausieren, solange Control gedrückt ist",
        enableWithControl: "Gesten aktivieren, solange Control gedrückt ist",
        showIndicator: "Anzeige beim Ziehen einblenden",
        openAtLogin: "Bei der Anmeldung öffnen",
        language: "Sprache",
        accessibilityNeeded: "Bedienungshilfen-Zugriff erforderlich …",
        quit: "Beenden",
        loginItemError: "Die Anmeldeeinstellung konnte nicht geändert werden"
    )

    static let portuguese = Strings(
        previousDesktop: "Mesa anterior",
        nextDesktop: "Próxima mesa",
        noMoreDesktops: "Não há mais mesas",
        missionControl: "Mission Control",
        appWindows: "Janelas do app",
        closeAppWindows: "Fechar janelas do app",
        backToDesktop: "Voltar à mesa",
        backToApp: "Voltar ao app",
        fullScreen: "Tela cheia",
        gesturesEnabled: "Gestos ativados",
        pauseWithControl: "Pausar gestos ao manter Control pressionado",
        enableWithControl: "Ativar gestos ao manter Control pressionado",
        showIndicator: "Mostrar indicador ao arrastar",
        openAtLogin: "Abrir ao iniciar sessão",
        language: "Idioma",
        accessibilityNeeded: "Permissão de Acessibilidade necessária…",
        quit: "Sair",
        loginItemError: "Não foi possível alterar o início de sessão"
    )

    static let italian = Strings(
        previousDesktop: "Scrivania precedente",
        nextDesktop: "Scrivania successiva",
        noMoreDesktops: "Nessun’altra scrivania",
        missionControl: "Mission Control",
        appWindows: "Finestre dell’app",
        closeAppWindows: "Chiudi le finestre dell’app",
        backToDesktop: "Torna alla scrivania",
        backToApp: "Torna all’app",
        fullScreen: "Schermo intero",
        gesturesEnabled: "Gesti attivati",
        pauseWithControl: "Sospendi i gesti tenendo premuto Control",
        enableWithControl: "Attiva i gesti tenendo premuto Control",
        showIndicator: "Mostra indicatore durante il trascinamento",
        openAtLogin: "Apri al login",
        language: "Lingua",
        accessibilityNeeded: "Autorizzazione Accessibilità necessaria…",
        quit: "Esci",
        loginItemError: "Impossibile modificare l’apertura al login"
    )
}
