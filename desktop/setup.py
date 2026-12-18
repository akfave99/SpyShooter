import os

from setuptools import setup

setup(
    name="SpyShooter",
    version="0.1.5",
    app=["SpyShooter.py"],
    data_files=[("desktop_source", ["app.py", "data.py", "notifications.py", "traffic.py", "explanation.py"]), ("spyshooter_source", ["../spyshooter"]), ("assets/public", ["../assets/public/spyshooter-icon.png", "../assets/public/spyshooter-icon-128.png"]), ("ThirdPartyLicenses", ["../LICENSE", "../THIRD_PARTY_NOTICES.md", "../third_party"]), ("ThirdPartyLicenses/tools", ["../tools/sign_resources.py"]), ("scripts", ["../scripts/_correlate_common.py", "../scripts/snitch_helper.py",
                            "../scripts/shark_helper.py", "../scripts/mic_helper.py"])],
    options={"py2app": {
        "iconfile": "../assets/public/SpyShooter.icns",
        "no_strip": True,
        "includes": ["PySide6.QtCore", "PySide6.QtGui", "PySide6.QtWidgets", "rumps", "Security", "UserNotifications", "sqlcipher3.dbapi2"],
        "packages": ["spyshooter", "sqlcipher3", "click", "httpx", "httpcore", "anyio", "certifi", "idna", "h11", "openpyxl", "et_xmlfile", "psutil"],
        "plist": {"CFBundleIdentifier": "com.akfave99.spyshooter.desktop",
                  "CFBundleName": "SpyShooter", "CFBundleShortVersionString": "0.1.5", "CFBundleVersion": "0.1.5",
                  "SpyShooterSigningTeamIdentifier": os.environ.get("SPYSHOOTER_SIGN_TEAM_ID", ""),
                  "LSMinimumSystemVersion": "26.0",
                  "LSUIElement": True},
    }},
    setup_requires=["py2app"],
)
