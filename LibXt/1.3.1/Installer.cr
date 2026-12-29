class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                          \
                                 --sysconfdir=/etc                       \
                                 --localstatedir=/var                    \
                                 --disable-static                        \
                                 --docdir=/usr/share/doc/#{versionName}  \
                                 --with-appdefaultdir=/etc/X11/app-defaults",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
