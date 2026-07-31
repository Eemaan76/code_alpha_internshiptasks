import Navbar from './components/Navbar'
import Footer from './components/Footer'
import ToastContainer from './components/ToastContainer'
import Home from './pages/Home'
import { FlashcardProvider } from './context/FlashcardContext'
import { ToastProvider } from './context/ToastContext'

export default function App() {
  return (
    <FlashcardProvider>
      <ToastProvider>
        <div className="relative flex min-h-screen flex-col overflow-x-hidden">
          <div
            className="pointer-events-none absolute inset-0 -z-10 overflow-hidden"
            aria-hidden="true"
          >
            <div className="gradient-primary absolute -left-32 -top-32 h-96 w-96 rounded-full opacity-[0.07] blur-3xl" />
            <div className="gradient-secondary absolute -bottom-32 -right-32 h-96 w-96 rounded-full opacity-[0.08] blur-3xl" />
          </div>

          <Navbar />
          <main className="flex-1">
            <Home />
          </main>
          <Footer />
          <ToastContainer />
        </div>
      </ToastProvider>
    </FlashcardProvider>
  )
}
