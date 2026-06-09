
SECRET_KEY='dev'
DEBUG=True
ALLOWED_HOSTS=['*']
INSTALLED_APPS=['django.contrib.admin','django.contrib.auth','django.contrib.contenttypes','django.contrib.sessions','django.contrib.messages','django.contrib.staticfiles','core']
MIDDLEWARE=['django.middleware.security.SecurityMiddleware','django.contrib.sessions.middleware.SessionMiddleware','django.middleware.common.CommonMiddleware','django.contrib.auth.middleware.AuthenticationMiddleware','django.contrib.messages.middleware.MessageMiddleware']
ROOT_URLCONF='lifejourney.urls'
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'
TEMPLATES=[{'BACKEND':'django.template.backends.django.DjangoTemplates','DIRS':['templates'],'APP_DIRS':True,'OPTIONS':{'context_processors':['django.template.context_processors.request','django.contrib.auth.context_processors.auth','django.contrib.messages.context_processors.messages']}}]
DATABASES={'default':
           {'ENGINE': 'django.db.backends.mysql', 
            'NAME': 'life',        
            'USER': 'root',                      
            'PASSWORD': 'M$p@1234',              
            'HOST': '',                      
            'PORT': '',                   
            'OPTIONS': {
            'charset': 'utf8mb4',
         },}}
STATIC_URL='/static/'
