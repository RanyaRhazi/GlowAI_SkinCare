import { Component, AfterViewInit, Renderer2 } from '@angular/core';
import { NgClass, NgFor } from '@angular/common';
import { FormsModule } from '@angular/forms';

@Component({
  selector: 'app-home',
  standalone: true,
  imports: [NgFor, FormsModule, NgFor, NgClass],
  templateUrl: './home.component.html',
  styleUrl: './home.component.scss',
})
export class HomeComponent implements AfterViewInit {
  steps = [
    { title: 'Step 1', image: '/home/carousel/step1.png', description: 'Welcome to Glow AI!' },
    { title: 'Step 2', image: '/home/carousel/step2.png', description: 'Discover AI-powered skincare.' },
    { title: 'Step 3', image: '/home/carousel/step3.png', description: 'Get your personalized routine.' },
  ];

  currentStep = 1;

  constructor(private renderer: Renderer2) {}

  ngAfterViewInit(): void {
    this.setupIntersectionObserver();
  }

  setupIntersectionObserver(): void {
    const stepElements = document.querySelectorAll('.step');
    console.log('Found step elements:', stepElements);
  
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          const index = Array.from(stepElements).indexOf(entry.target);
  
          console.log(`Step index: ${index}, isIntersecting: ${entry.isIntersecting}`);
  
          if (entry.isIntersecting) {
            this.currentStep = index;
            console.log(`Step ${index + 1} is now active.`);
  
            // Add active class to step and nested elements
            this.renderer.addClass(entry.target, 'active');
            const title = entry.target.querySelector('h3');
            const image = entry.target.querySelector('img');
            const description = entry.target.querySelector('p');
  
            if (title) this.renderer.addClass(title, 'active');
            if (image) this.renderer.addClass(image, 'active');
            if (description) this.renderer.addClass(description, 'active');
          } else {
            console.log(`Step ${index + 1} is no longer active.`);
  
            // Remove active class from step and nested elements
            this.renderer.removeClass(entry.target, 'active');
            const title = entry.target.querySelector('h3');
            const image = entry.target.querySelector('img');
            const description = entry.target.querySelector('p');
  
            if (title) this.renderer.removeClass(title, 'active');
            if (image) this.renderer.removeClass(image, 'active');
            if (description) this.renderer.removeClass(description, 'active');
          }
        });
      },
      { rootMargin: '0px', threshold: 0.6 } // Adjust threshold if necessary
    );
  
    stepElements.forEach((element, index) => {
      console.log(`Observing step ${index + 1}:`, element);
      observer.observe(element);
    });
  }
  
  
}
