class Target < ISM::Software
    
    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr                          \
                                    --sysconfdir=/etc                       \
                                    --localstatedir=/var                    \
                                    --disable-static                        \
                                    --docdir=/usr/share/doc/#{versionName}  \
                                    --with-appdefaultdir=/etc/X11/app-defaults",
                        path:       buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
